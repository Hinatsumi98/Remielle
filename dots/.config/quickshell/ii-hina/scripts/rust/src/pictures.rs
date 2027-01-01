use crate::Result;
use image::{DynamicImage, ImageDecoder, ImageReader};

/// Opens a picture the right way up
pub fn open(path: &str) -> Result<DynamicImage> {
    let mut reader = ImageReader::open(path)?.with_guessed_format()?;
    reader.no_limits(); // Upscaled wallpapers can be larger than the default limit
    let mut decoder = reader.into_decoder()?;
    let orientation = decoder.orientation()?;
    let mut picture = DynamicImage::from_decoder(decoder)?;
    picture.apply_orientation(orientation);
    Ok(picture)
}
