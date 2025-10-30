# 3D Bivariate Climate Map of India

A 3D visualization combining temperature, precipitation, and elevation data using bivariate choropleth mapping and rayshader terrain rendering.

## Overview

This project creates a 3D terrain visualization of India where elevation is represented as height and climate variables (temperature and precipitation) are encoded as bivariate colors. The visualization reveals spatial patterns in India's climate diversity through a quantile-based 7×7 color classification scheme.

## Data Sources

**WorldClim v2.1** - Global climate data at 10 arc-minute resolution (~18 km):

## DATASET : https://www.worldclim.org/data/worldclim21.html

- **Bio 1**: Annual Mean Temperature (`wc2.1_10m_bio_1.tif`)
- **Bio 12**: Annual Precipitation (`wc2.1_10m_bio_12.tif`)
- **Elevation**: Digital Elevation Model (`wc2.1_10m_elev.tif`)

# R Packages:

terra # Spatial raster data processing
ggplot2 # Visualization framework
rayshader # 3D terrain rendering

## Processing Pipeline

1. **Data Loading**: Load raster files using `terra::rast()`
2. **Spatial Cropping**: Crop to India extent (68°E-98°E, 8°N-38°N)
3. **Resampling**: Resize temperature/precipitation matrices to match elevation grid
4. **Classification**: Quantile-based binning into 7 categories per variable
5. **Color Mapping**: Assign RGB values from 7×7 bivariate color matrix
6. **3D Rendering**: Generate terrain with shadows, water detection, and color overlay
7. **Export**: Save high-resolution PNG (5000×4000 pixels)

# Classification

quantile(..., probs = seq(0, 1, length.out = 7)) # 7 bins per variable

# Color Scheme

7×7 bivariate color matrix encoding:

- **Rows**: Temperature (low → high)
- **Columns**: Precipitation (low → high)
- **Total colors**: 49 unique combinations

# Output

- **Format**: PNG
- **Resolution**: 5000×4000 pixels (print quality)
- **Location**: `outputs/figures/india_3D_climate_varied.png`
- **File size**: ~15-25 MB depending on complexity

# Performance Notes

- Processing time: 3-5 minutes on modern hardware
- Memory usage: ~4-6 GB during processing
- Nested loops for resampling could be optimized with `terra::resample()`
- Large output resolution may require additional processing time

# Data Format

- Format: GeoTIFF (.tif)
- CRS: WGS84 (EPSG:4326)
- Resolution: 10 arc-minutes
- Values: Continuous (temperature in °C × 10, precipitation in mm)

# Output

- Format: PNG
- Color space: RGB
- Bit depth: 8-bit per channel
