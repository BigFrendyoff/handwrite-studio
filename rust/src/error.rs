use thiserror::Error;

/// Unified error type for the Handwrite native core.
#[derive(Debug, Error)]
pub enum HandwriteError {
    #[error("Failed to parse font: {0}")]
    FontParse(String),

    #[error("Invalid layout configuration: {0}")]
    InvalidConfig(String),

    #[error("Layout failed: {0}")]
    Layout(String),

    #[error("Rendering failed: {0}")]
    Render(String),

    #[error("PDF generation failed: {0}")]
    Pdf(String),

    #[error("Stroke tracing failed: {0}")]
    Trace(String),

    #[error("Export failed: {0}")]
    Export(String),

    #[error("Operation cancelled")]
    Cancelled,

    #[error("I/O error: {0}")]
    Io(#[from] std::io::Error),
}

pub type HandwriteResult<T> = Result<T, HandwriteError>;
