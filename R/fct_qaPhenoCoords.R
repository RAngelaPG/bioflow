#' Mapped columns for the Phenotype QA/QC modules
#'
#' @description Two different kinds of row/column information are mapped:
#' \itemize{
#'   \item \code{row}/\code{col}: FIELD COORDINATES. Used for the spatial adjustment
#'         (splines) in the models and for every map / heatmap of the field
#'         (experiment grid, plot conflicts, trait grid, field view).
#'   \item \code{rowDes}/\code{colDes}: DESIGN FACTORS (row/column blocks). Only used
#'         as design factors: random effects in the models (SOA, Model-Based QA/QC)
#'         and in the tables of design factors.
#' }
#'
#' @noRd

#' TRUE when the field coordinates row and col are mapped
#' @noRd
qaHasCoords <- function(params){
  if(is.null(params) || !is.data.frame(params) || !all(c("parameter", "value") %in% colnames(params))) return(FALSE)
  v <- as.character(params$value[match(c("row", "col"), params$parameter)])
  all(!is.na(v) & nzchar(v))
}

#' Message shown when the field coordinates are not mapped
#' @noRd
qaNoDesignMsg <- function(params = NULL, sep = "<br>"){
  hasDes <- !is.null(params) && all(c("rowDes", "colDes") %in% params$parameter)
  lines <- c("The field coordinates 'row' and 'col' are not mapped, so this map is not available.",
             if(hasDes) "'rowDes'/'colDes' are design factors: they are used in the models, not to draw the field." else NULL,
             "Map 'row' and 'col' in 'Data Retrieval' if the occurrence has field coordinates.")
  paste(lines, collapse = sep) # one sentence per line (plotly annotations accept <br>)
}

#' Pheno table with mapped (non-trait) columns renamed to their parameter names.
#' A raw column mapped to several parameters (e.g. the same column as 'row' and
#' 'rowDes') is copied so every parameter exists. Raw columns that happen to be
#' called row/col/rowDes/colDes but were NOT mapped are blanked, so they are never
#' used as coordinates or design factors by accident.
#' @noRd
qaMapPheno <- function(pheno, params){
  raw <- as.data.frame(pheno)
  pheno <- raw
  params <- as.data.frame(params)
  mp <- params[params$parameter != "trait", , drop = FALSE]
  colnames(pheno) <- cgiarBase::replaceValues(colnames(pheno), Search = mp$value, Replace = mp$parameter)
  for(i in seq_len(nrow(mp))){
    par <- as.character(mp$parameter[i]); val <- as.character(mp$value[i])
    if(!(par %in% colnames(pheno)) && val %in% colnames(raw)) pheno[[par]] <- raw[[val]]
  }
  for(cc in setdiff(c("row", "col", "rowDes", "colDes"), mp$parameter)){
    if(cc %in% colnames(pheno)) pheno[[cc]] <- NA
  }
  pheno[, !duplicated(colnames(pheno)), drop = FALSE]
}
