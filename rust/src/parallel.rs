use std::sync::OnceLock;

use rayon::{ThreadPool, ThreadPoolBuilder};

/// Detect available hardware threads dynamically on all platforms (Windows, macOS, Linux, Android).
pub fn available_cores() -> usize {
    std::thread::available_parallelism()
        .map(|n| n.get())
        .unwrap_or(4)
}

/// Dynamic worker thread count for CPU-bound work (layout shaping, tracing, stroke fitting, export prep).
///
/// Leaves 1 thread free on multi-core devices so the Flutter UI / OS stays responsive,
/// and caps Android concurrency to reduce thermal throttling and memory pressure.
pub fn compute_thread_count() -> usize {
    let cores = available_cores();
    if cfg!(target_os = "android") {
        if cores <= 2 {
            cores.max(1)
        } else {
            (cores - 1).min(6)
        }
    } else if cores <= 2 {
        cores.max(1)
    } else {
        cores - 1
    }
}

/// Dynamic concurrency limit for simultaneous `HighAccuracy` full-page rasters,
/// bounded by both `compute_thread_count()` and an estimated RAM budget.
///
/// Even when fewer pages run concurrently than available threads, inner per-page stages
/// (`fit_strokes`, `tune_strokes`) share the same Rayon pool and utilize the remaining cores.
pub fn high_accuracy_page_concurrency(page_width_pt: f32, page_height_pt: f32) -> usize {
    let max_threads = compute_thread_count();
    let raster_scale = if page_width_pt > 900.0 { 2.0_f64 } else { 8.0_f64 };
    let w = (f64::from(page_width_pt) * raster_scale).max(1.0);
    let h = (f64::from(page_height_pt) * raster_scale).max(1.0);
    // Peak per-page working set during high-accuracy trace is ~8 bytes/pixel
    // (strength f32 + occupancy u32, after dropping alpha/mask).
    let est_bytes_per_page = (w * h * 8.0).max(16.0 * 1024.0 * 1024.0);

    let budget_bytes: f64 = if cfg!(target_os = "android") {
        // Conservative RAM budget on mobile devices.
        450.0 * 1024.0 * 1024.0
    } else {
        // Desktop RAM budget (~2 GiB for simultaneous page rasters).
        2048.0 * 1024.0 * 1024.0
    };

    let by_memory = (budget_bytes / est_bytes_per_page).floor().max(1.0) as usize;
    let cap = if cfg!(target_os = "android") { 4 } else { 8 };
    by_memory.min(max_threads).min(cap).max(1)
}

static COMPUTE_POOL: OnceLock<ThreadPool> = OnceLock::new();

/// Shared dynamically-sized Rayon thread pool for `handwrite_core`.
pub fn compute_pool() -> &'static ThreadPool {
    COMPUTE_POOL.get_or_init(|| {
        let threads = compute_thread_count();
        ThreadPoolBuilder::new()
            .num_threads(threads)
            .thread_name(|i| format!("handwrite-worker-{i}"))
            .build()
            .unwrap_or_else(|_| {
                ThreadPoolBuilder::new()
                    .build()
                    .expect("Failed to initialize fallback rayon thread pool")
            })
    })
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn dynamic_thread_counts_are_valid() {
        let threads = compute_thread_count();
        assert!(threads >= 1);
        assert!(threads <= available_cores());

        let std_conc = high_accuracy_page_concurrency(600.0, 1200.0);
        assert!(std_conc >= 1 && std_conc <= threads);

        let huawei_conc = high_accuracy_page_concurrency(1440.0, 1920.0);
        assert!(huawei_conc >= 1 && huawei_conc <= threads);
    }
}
