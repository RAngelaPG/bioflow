#' Anonymize genotype names before rendering a shareable report
#'
#' @description Replaces the real names of designations, mothers and fathers
#' (and the gid) by generic codes in a copy of the bioflow data object, so a
#' dashboard can be shared without revealing confidential germplasm names.
#' The same real name always gets the same code in every table, so the report
#' stays internally consistent (a mother that is also a designation keeps one
#' code). Designations get "G0001", "G0002", ...; names that only appear as
#' parents get "P0001", ... Codes follow the alphabetical order of the names.
#'
#' Values that combine an environment and a designation (e.g. "ENV1:G1", used
#' by GxE predictions) are translated piece by piece.
#'
#' @param result bioflow data object (data(), as used by the reports)
#' @return list(result = anonymized copy, key = data.frame(originalName, code, role))
#' @noRd
anonymizeGermplasm <- function(result){
  if(is.null(result)) return(list(result = NULL, key = NULL))
  obj <- result

  colOf <- function(meta, par){
    if(is.null(meta) || !is.data.frame(meta)) return(character(0))
    v <- as.character(meta$value[meta$parameter %in% par])
    v[!is.na(v) & nzchar(v)]
  }
  pull <- function(df, cols){
    if(is.null(df) || !is.data.frame(df)) return(character(0))
    cols <- intersect(cols, colnames(df))
    unique(as.character(unlist(df[, cols, drop = FALSE], use.names = FALSE)))
  }
  clean <- function(x){ x <- unique(as.character(x)); x[!is.na(x) & nzchar(x) & !(x %in% c("0", "NA", "unknown"))] }

  # ---- columns holding germplasm names in each table
  phenoDesig <- colOf(obj$metadata$pheno, "designation")
  phenoPar   <- colOf(obj$metadata$pheno, c("mother", "father"))
  phenoGid   <- colOf(obj$metadata$pheno, "gid")
  pedDesig   <- c(colOf(obj$metadata$pedigree, "designation"), "designation")
  pedPar     <- c(colOf(obj$metadata$pedigree, c("mother", "father")), "mother", "father")
  qtlDesig   <- c(colOf(obj$metadata$qtl, "designation"), "designation")

  # ---- dictionary: real name -> code
  predDesig <- if(is.data.frame(obj$predictions) && "effectType" %in% colnames(obj$predictions)){
    obj$predictions$designation[obj$predictions$effectType %in% "designation"]
  } else character(0)
  desig <- clean(c(pull(obj$data$pheno, phenoDesig), pull(obj$data$pedigree, pedDesig),
                   pull(obj$data$qtl, qtlDesig), predDesig))
  parents <- clean(c(pull(obj$data$pheno, phenoPar), pull(obj$data$pedigree, pedPar),
                     if(is.data.frame(obj$predictions)) pull(obj$predictions, c("mother", "father")) else character(0)))
  parentsOnly <- setdiff(parents, desig)
  desig <- sort(desig); parentsOnly <- sort(parentsOnly)
  width <- max(4, nchar(length(desig)), nchar(length(parentsOnly)))
  dict <- c(stats::setNames(sprintf(paste0("G%0", width, "d"), seq_along(desig)), desig),
            stats::setNames(sprintf(paste0("P%0", width, "d"), seq_along(parentsOnly)), parentsOnly))

  # ---- translation of a vector (exact match, or piece by piece for "a:b" values)
  tr <- function(x){
    if(is.null(x) || length(dict) == 0) return(x)
    wasFactor <- is.factor(x)
    y <- as.character(x)
    hit <- !is.na(y) & y %in% names(dict)
    y[hit] <- dict[y[hit]]
    comp <- which(!hit & !is.na(y) & grepl(":", y, fixed = TRUE))
    if(length(comp) > 0){
      y[comp] <- vapply(strsplit(y[comp], ":", fixed = TRUE), function(p){
        k <- p %in% names(dict); p[k] <- dict[p[k]]; paste(p, collapse = ":")
      }, character(1))
    }
    if(wasFactor) factor(y) else y
  }
  trCols <- function(df, cols){
    if(is.null(df) || !is.data.frame(df)) return(df)
    for(cc in intersect(unique(cols), colnames(df))) df[[cc]] <- tr(df[[cc]])
    df
  }
  # gid identifies the germplasm in the database: replace it with the code of its designation
  gidFrom <- function(df, gidCols, desigCol){
    if(is.null(df) || !is.data.frame(df)) return(df)
    for(g in intersect(gidCols, colnames(df))){
      df[[g]] <- if(length(desigCol) > 0 && desigCol[1] %in% colnames(df)) as.character(df[[desigCol[1]]]) else NA
    }
    df
  }

  # ---- apply to every place the reports read germplasm names from
  obj$data$pheno <- gidFrom(trCols(obj$data$pheno, c(phenoDesig, phenoPar)), phenoGid, phenoDesig)
  obj$data$pedigree <- trCols(obj$data$pedigree, c(pedDesig, pedPar))
  obj$data$qtl <- trCols(obj$data$qtl, qtlDesig)
  if(is.data.frame(obj$predictions)){
    obj$predictions <- trCols(obj$predictions, c("designation", "mother", "father"))
    if("gid" %in% colnames(obj$predictions)) obj$predictions$gid <- obj$predictions$designation
  }
  # marker matrices / other tables indexed by designation (row names)
  if(is.matrix(obj$data$geno) && !is.null(rownames(obj$data$geno))){
    rownames(obj$data$geno) <- tr(rownames(obj$data$geno))
  }

  key <- data.frame(originalName = names(dict), code = unname(dict),
                    role = ifelse(grepl("^G", dict), "designation", "parent only"),
                    stringsAsFactors = FALSE)
  list(result = obj, key = key)
}

#' Render a dashboard Rmd to HTML with a given data object
#'
#' @description Renders in a fresh temporary folder (so no stale .RData from a
#' previous render can be loaded by the Rmd) and evaluates the report with
#' \code{result} defined, keeping access to the caller's objects (input, ns, ...).
#' @param rdata optional .RData copied next to the report (previous behaviour);
#'   never used for anonymized reports, so real names cannot be loaded back.
#' @noRd
renderReportWithResult <- function(result, rmdName, outFormat, rdata = NULL,
                                   stripFiraFont = FALSE, envirParent = parent.frame()){
  src <- normalizePath(system.file("rmd", rmdName, package = "bioflow"))
  rdataSrc <- if(!is.null(rdata) && file.exists(rdata)) normalizePath(rdata) else NULL
  dir <- tempfile("report_"); dir.create(dir)
  owd <- setwd(dir); on.exit(setwd(owd), add = TRUE)
  file.copy(src, "report.Rmd", overwrite = TRUE)
  if(!is.null(rdataSrc)) file.copy(rdataSrc, basename(rdata), overwrite = TRUE)
  env <- new.env(parent = envirParent)
  assign("result", result, envir = env)
  out <- rmarkdown::render("report.Rmd", params = list(toDownload = TRUE), output_format = outFormat,
                           envir = env, quiet = TRUE)
  if(stripFiraFont){
    html <- rawToChar(readBin(out, "raw", n = file.info(out)$size))
    font_css <- paste0("(?s)<style type=\"text/css\">\\s*@font-face\\s*\\{", "\\s*font-family:\\s*'Fira Code'.*?</style>")
    if(grepl(font_css, html, perl = TRUE)){ html <- sub(font_css, "", html, perl = TRUE); writeBin(charToRaw(html), out) }
  }
  out
}
