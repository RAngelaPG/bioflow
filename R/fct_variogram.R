#' Empirical semivariogram of residuals on the field grid (row x col)
#'
#' @description Sample semivariogram used to check whether spatial structure is
#' left in the residuals of a single occurrence (as in ASReml's variogram plot):
#'   gamma(dr, dc) = 1/2 * mean( (e_i - e_j)^2 )  over all pairs of plots with
#'   |row_i - row_j| = dr and |col_i - col_j| = dc.
#' A flat surface means no spatial pattern remains; a surface that keeps growing
#' with the distance means a trend is left in the field.
#'
#' @param row,col numeric field coordinates (mapped 'row' and 'col')
#' @param e residuals (plots with NA residual or coordinates are ignored)
#' @param maxLag maximum lag shown in each direction (default: half of the field, at most 15)
#' @return data.frame(rowLag, colLag, gamma, nPairs)
#' @noRd
variogramRC <- function(row, col, e, maxLag = NULL){
  row <- suppressWarnings(as.numeric(as.character(row)))
  col <- suppressWarnings(as.numeric(as.character(col)))
  e <- suppressWarnings(as.numeric(e))
  ok <- is.finite(row) & is.finite(col) & is.finite(e)
  row <- row[ok]; col <- col[ok]; e <- e[ok]
  n <- length(e)
  if(n < 4) return(NULL)
  if(is.null(maxLag)){
    # all lags of the field, as ASReml's varioGram (lags with few pairs are hidden when plotting)
    maxLag <- c(row = min(40, diff(range(row))), col = min(40, diff(range(col))))
  }else{ maxLag <- rep(maxLag, length.out = 2); names(maxLag) <- c("row", "col") }
  maxLag[maxLag < 1] <- 1
  # all pairs i < j (vectorised by blocks to keep memory bounded on large trials)
  sumSq <- matrix(0, maxLag["row"] + 1, maxLag["col"] + 1)
  cnt   <- matrix(0, maxLag["row"] + 1, maxLag["col"] + 1)
  for(i in seq_len(n - 1)){
    j  <- (i + 1):n
    dr <- abs(row[j] - row[i]); dc <- abs(col[j] - col[i])
    keep <- dr <= maxLag["row"] & dc <= maxLag["col"]
    if(!any(keep)) next
    idx <- cbind(dr[keep] + 1, dc[keep] + 1)
    d2  <- (e[j][keep] - e[i])^2
    # accumulate by lag cell
    key <- (idx[, 2] - 1) * nrow(sumSq) + idx[, 1]
    s   <- tapply(d2, key, sum); k <- tapply(d2, key, length)
    pos <- as.integer(names(s))
    sumSq[pos] <- sumSq[pos] + s
    cnt[pos]   <- cnt[pos] + k
  }
  out <- expand.grid(rowLag = 0:maxLag["row"], colLag = 0:maxLag["col"])
  out$nPairs <- as.vector(cnt)
  out$gamma  <- ifelse(out$nPairs > 0, as.vector(sumSq) / (2 * out$nPairs), NA_real_)
  out[!(out$rowLag == 0 & out$colLag == 0), , drop = FALSE]
}

#' Plotly surface of the sample semivariogram, drawn like ASReml's plot(varioGram(fit)):
#' x = row lag, y = col lag, semivariance axis starting at 0, origin (0,0) = 0 and a
#' wire-frame look (mesh lines on a light surface). Lags supported by fewer than
#' 'minPairs' pairs of plots are not drawn (they are very noisy at the field edges).
#' @noRd
plotVariogramRC <- function(vg, title = "Sample variogram of the residuals", minPairs = 10){
  if(is.null(vg) || nrow(vg) == 0 || all(is.na(vg$gamma))){
    return(plotly::plot_ly() %>% plotly::add_annotations(text = "Not enough plots with field coordinates (row/col) to compute the variogram.",
                                                         x = 0.5, y = 0.5, showarrow = FALSE))
  }
  vg <- rbind(data.frame(rowLag = 0, colLag = 0, nPairs = Inf, gamma = 0), vg[, c("rowLag", "colLag", "nPairs", "gamma")])
  vg$gamma[vg$nPairs < minPairs] <- NA
  rl <- sort(unique(vg$rowLag)); cl <- sort(unique(vg$colLag))
  rl <- rl[rl <= max(vg$rowLag[!is.na(vg$gamma)])]; cl <- cl[cl <= max(vg$colLag[!is.na(vg$gamma)])]
  vg <- vg[vg$rowLag %in% rl & vg$colLag %in% cl, ]
  # z[i, j]: i = col lag (plotly rows follow y), j = row lag (plotly columns follow x)
  z <- matrix(NA_real_, length(cl), length(rl))
  z[cbind(match(vg$colLag, cl), match(vg$rowLag, rl))] <- vg$gamma
  zMax <- max(z, na.rm = TRUE)
  plotly::plot_ly(x = rl, y = cl, z = z, type = "surface", colorscale = "Viridis",
                  cmin = 0, cmax = zMax, # colour by semivariance, same scale as the vertical axis
                  colorbar = list(title = "semivariance", len = 0.6),
                  contours = list(x = list(show = TRUE, color = "#2b2b2b", width = 1),
                                  y = list(show = TRUE, color = "#2b2b2b", width = 1)),
                  hovertemplate = "row lag: %{x}<br>col lag: %{y}<br>semivariance: %{z:.3f}<extra></extra>") %>%
    plotly::layout(title = title,
                   scene = list(xaxis = list(title = "row lag"), yaxis = list(title = "col lag"),
                                zaxis = list(title = "semivariance", range = c(0, zMax * 1.05)),
                                camera = list(eye = list(x = 1.6, y = -1.6, z = 0.9)),
                                aspectmode = "manual", aspectratio = list(x = 1, y = 1, z = 0.7)))
}
