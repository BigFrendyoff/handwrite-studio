use std::io::Write;
use std::path::{Path, PathBuf};

use zip::write::SimpleFileOptions;
use zip::{CompressionMethod, ZipWriter};

use crate::error::{HandwriteError, HandwriteResult};
use crate::export::sdocx::{export_sdocx_file, SdocxMediaAsset, SdocxPageInput};

/// Result of exporting a full `.sdocx` note plus optional split parts and parts ZIP bundle.
#[derive(Debug, Clone)]
pub struct SdocxPartsResult {
    pub full_path: PathBuf,
    pub part_paths: Vec<PathBuf>,
    pub parts_zip_path: Option<PathBuf>,
    pub stroke_count: usize,
}

/// Export the full `.sdocx` file and optionally split it into lightweight `parts/` files +
/// `<file_stem> — части.zip` matching `convert.py`'s `part_ranges` and `write_part`.
#[allow(clippy::too_many_arguments)]
pub fn export_sdocx_with_parts(
    output_dir: &Path,
    file_stem: &str,
    title: &str,
    pages: &[SdocxPageInput],
    background_asset: Option<&SdocxMediaAsset>,
    generate_parts: bool,
    pages_per_part: u32,
    part_max_kb: u32,
) -> HandwriteResult<SdocxPartsResult> {
    std::fs::create_dir_all(output_dir)?;

    let full_path = output_dir.join(format!("{file_stem}.sdocx"));
    let built = export_sdocx_file(&full_path, title, pages, background_asset)?;

    if !generate_parts || pages.is_empty() {
        return Ok(SdocxPartsResult {
            full_path,
            part_paths: Vec::new(),
            parts_zip_path: None,
            stroke_count: built.stroke_count,
        });
    }

    let parts_dir = output_dir.join("parts");
    std::fs::create_dir_all(&parts_dir)?;

    let page_limit = pages_per_part.max(1) as usize;
    let size_limit = (part_max_kb.max(1) as usize) * 1000;
    let total_pages = pages.len();
    let digits = total_pages.to_string().len().max(2);

    let sum_page_sizes: usize = built.page_compressed_sizes.iter().sum();
    let overhead = built.bytes.len().saturating_sub(sum_page_sizes) + 8000;

    let ranges = compute_part_ranges(&built.page_compressed_sizes, overhead, page_limit, size_limit);
    let mut part_paths = Vec::new();
    for (start, end) in ranges {
        write_part_recursive(
            &parts_dir,
            file_stem,
            title,
            pages,
            background_asset,
            start,
            end,
            digits,
            size_limit,
            &mut part_paths,
        )?;
    }

    let zip_path = parts_dir.join(format!("{file_stem} — части.zip"));
    let zip_file = std::fs::File::create(&zip_path)?;
    let mut archive = ZipWriter::new(zip_file);
    let options = SimpleFileOptions::default().compression_method(CompressionMethod::Stored);
    for part in &part_paths {
        let name = part
            .file_name()
            .and_then(|n| n.to_str())
            .ok_or_else(|| HandwriteError::Export("Invalid part filename".to_string()))?;
        archive
            .start_file(name, options)
            .map_err(|err| HandwriteError::Export(format!("Parts ZIP failed: {err}")))?;
        let data = std::fs::read(part)?;
        archive.write_all(&data)?;
    }
    archive
        .finish()
        .map_err(|err| HandwriteError::Export(format!("Parts ZIP finish failed: {err}")))?;

    Ok(SdocxPartsResult {
        full_path,
        part_paths,
        parts_zip_path: Some(zip_path),
        stroke_count: built.stroke_count,
    })
}

fn compute_part_ranges(
    page_sizes: &[usize],
    overhead: usize,
    page_limit: usize,
    size_limit: usize,
) -> Vec<(usize, usize)> {
    let mut ranges = Vec::new();
    let mut start = 0_usize;
    let mut acc_size = overhead;
    for (idx, &psz) in page_sizes.iter().enumerate() {
        if idx > start && (idx - start >= page_limit || acc_size + psz > size_limit) {
            ranges.push((start, idx));
            start = idx;
            acc_size = overhead;
        }
        acc_size += psz;
    }
    ranges.push((start, page_sizes.len()));
    ranges
}

#[allow(clippy::too_many_arguments)]
fn write_part_recursive(
    parts_dir: &Path,
    file_stem: &str,
    title: &str,
    all_pages: &[SdocxPageInput],
    background_asset: Option<&SdocxMediaAsset>,
    start: usize,
    end: usize,
    digits: usize,
    size_limit: usize,
    out_paths: &mut Vec<PathBuf>,
) -> HandwriteResult<()> {
    let a = start + 1;
    let b = end;
    let span = if a == b {
        format!("{a:0digits$}")
    } else {
        format!("{a:0digits$}–{b:0digits$}")
    };
    let part_title = format!("{title} — стр. {span}");
    let part_filename = format!("{file_stem} — стр. {span}.sdocx");
    let part_path = parts_dir.join(part_filename);

    let built = export_sdocx_file(
        &part_path,
        &part_title,
        &all_pages[start..end],
        background_asset,
    )?;

    if built.bytes.len() > size_limit && end - start > 1 {
        let _ = std::fs::remove_file(&part_path);
        let mid = (start + end) / 2;
        write_part_recursive(
            parts_dir,
            file_stem,
            title,
            all_pages,
            background_asset,
            start,
            mid,
            digits,
            size_limit,
            out_paths,
        )?;
        write_part_recursive(
            parts_dir,
            file_stem,
            title,
            all_pages,
            background_asset,
            mid,
            end,
            digits,
            size_limit,
            out_paths,
        )?;
        return Ok(());
    }

    out_paths.push(part_path);
    Ok(())
}
