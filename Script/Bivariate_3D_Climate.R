library(terra)
library(ggplot2)
library(rayshader)

var1 <- rast("C:/Users/sludg/OneDrive/Documents/Projects/Geospatial Projects/3D-Bivariate-Climate/data/wc2.1_10m_bio_1.tif")
var2 <- rast("C:/Users/sludg/OneDrive/Documents/Projects/Geospatial Projects/3D-Bivariate-Climate/data/wc2.1_10m_bio_12.tif")
dem_raster <- rast("C:/Users/sludg/OneDrive/Documents/Projects/Geospatial Projects/3D-Bivariate-Climate/data/wc2.1_10m_elev.tif")

india_extent <- ext(68, 98, 8, 38)
var1_cropped <- crop(var1, india_extent)
var2_cropped <- crop(var2, india_extent)
dem_cropped <- crop(dem_raster, india_extent)

temp_mat <- as.matrix(var1_cropped, wide = TRUE)
precip_mat <- as.matrix(var2_cropped, wide = TRUE)
elmat <- raster_to_matrix(dem_cropped)

temp_mat_resized <- matrix(NA, nrow = nrow(elmat), ncol = ncol(elmat))
precip_mat_resized <- matrix(NA, nrow = nrow(elmat), ncol = ncol(elmat))

for(i in 1:nrow(elmat)) {
  for(j in 1:ncol(elmat)) {
    row_idx <- max(1, min(nrow(temp_mat), round(i * nrow(temp_mat) / nrow(elmat))))
    col_idx <- max(1, min(ncol(temp_mat), round(j * ncol(temp_mat) / ncol(elmat))))
    temp_mat_resized[i, j] <- temp_mat[row_idx, col_idx]
    precip_mat_resized[i, j] <- precip_mat[row_idx, col_idx]
  }
}

quantile_temp <- quantile(temp_mat_resized, probs = seq(0, 1, length.out = 7), na.rm = TRUE)
quantile_precip <- quantile(precip_mat_resized, probs = seq(0, 1, length.out = 7), na.rm = TRUE)

temp_class <- matrix(cut(as.vector(temp_mat_resized), breaks = quantile_temp, include.lowest = TRUE, labels = FALSE), 
                     nrow = nrow(temp_mat_resized), ncol = ncol(temp_mat_resized))
precip_class <- matrix(cut(as.vector(precip_mat_resized), breaks = quantile_precip, include.lowest = TRUE, labels = FALSE), 
                       nrow = nrow(precip_mat_resized), ncol = ncol(precip_mat_resized))

bivar_colors <- matrix(c(
  "#08519c", "#3182bd", "#6baed6", "#9ecae1", "#c6dbef", "#deebf7", "#f7fbff",
  "#54278f", "#756bb1", "#9e9ac8", "#bcbddc", "#dadaeb", "#efedf5", "#fcfbfd",
  "#006d2c", "#31a354", "#74c476", "#a1d99b", "#c7e9c0", "#e5f5e0", "#f7fcf5",
  "#a63603", "#e6550d", "#fd8d3c", "#fdae6b", "#fdd0a2", "#fee6ce", "#fff5eb",
  "#7f0000", "#b30000", "#d7301f", "#ef6548", "#fc8d59", "#fdbb84", "#fdd49e",
  "#8c2d04", "#cc4c02", "#ec7014", "#fe9929", "#fec44f", "#fee391", "#ffffd4",
  "#67000d", "#a50f15", "#cb181d", "#ef3b2c", "#fb6a4a", "#fc9272", "#fcbba1"
), nrow = 7, ncol = 7, byrow = TRUE)

color_matrix <- array(1, dim = c(nrow(elmat), ncol(elmat), 3))

for(i in 1:nrow(elmat)) {
  for(j in 1:ncol(elmat)) {
    if(!is.na(temp_class[i,j]) && !is.na(precip_class[i,j])) {
      hex_color <- bivar_colors[temp_class[i,j], precip_class[i,j]]
      rgb_vals <- col2rgb(hex_color) / 255
      color_matrix[i, j, 1] <- rgb_vals[1]
      color_matrix[i, j, 2] <- rgb_vals[2]
      color_matrix[i, j, 3] <- rgb_vals[3]
    }
  }
}

elmat %>%
  sphere_shade(texture = "imhof1", sunangle = 315) %>%
  add_water(detect_water(elmat), color = "#a8d5e2") %>%
  add_shadow(ray_shade(elmat, zscale = 50, sunaltitude = 20, sunangle = 315), 0.7) %>%
  add_shadow(ambient_shade(elmat, zscale = 50, maxsearch = 500), 0.6) %>%
  add_overlay(color_matrix, alphalayer = 0.8) %>%
  plot_3d(elmat, zscale = 50, fov = 0, theta = 330, zoom = 0.55, phi = 20, 
          windowsize = c(3000, 2400), background = "#f5e6dc")

Sys.sleep(3)

render_snapshot(filename = "india_3D_climate_varied.png", width = 5000, height = 4000)