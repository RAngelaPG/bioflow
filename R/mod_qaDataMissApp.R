#' qaPhenoApp UI Function
#'
#' @description A shiny Module.
#'
#' @param id,input,output,session Internal parameters for {shiny}.
#'
#' @noRd
#'
#' @importFrom shiny NS tagList
mod_qaDataMissApp_ui  <- function(id){
  ns <- NS(id)
  tagList(
    
    shiny::mainPanel(width = 12,
                     tabsetPanel( id=ns("tabsMain"),
                       type = "tabs",
                       tabPanel(div(icon("book"), "Information") ,
                                br(),
                                column(width = 6,
                                       h1(strong(span("Phenotype QA/QC Module - Missingness", style="color:darkcyan"))),
                                       h2(strong("Data Status (wait to be displayed):")),
                                       uiOutput(ns("warningMessage")),
                                       tags$br(),
                                       # example data is loaded only in Step 1 (Data consistency) to keep the guided workflow consistent
                                       tags$br(),
                                       img(src = "www/missd.png", height = 375, width = 450) # add an image
                                ),
                                column(width = 6,
                                       tags$body(
                                         h2(strong("Details")),
                                         p("The Missingness module identifies and summarizes missing information in phenotypic occurrence data across experimental 
                                           design variables and traits. It evaluates missingness by environment, replication, and block, detects potential 
                                           missingness patterns, and flags critical missing information that may affect downstream analyses. Users can review 
                                           records with missing values and distinguish observations intended for genomic prediction from records that should be 
                                           excluded from statistical analyses. The module generates warnings and summaries to support the preparation of an 
                                           analysis-ready dataset before the Single Occurrence (SOA) and Multi Occurrence Analysis."),
                                         h2(strong("Software used")),
                                         p("R Core Team (2021). R: A language and environment for statistical computing. R Foundation for Statistical Computing,
                                            Vienna, Austria. URL https://www.R-project.org/.")
                                       )
                                ),
                       ),
                       tabPanel(div(icon("arrow-right-to-bracket"), "Input steps"), value = "inputTabs",
                                tags$head(tags$style(HTML("
                                  .miss-cards { display:flex; gap:12px; flex-wrap:wrap; margin:10px 0 6px 0; }
                                  .miss-card { flex:1 1 180px; border-radius:8px; padding:10px 14px; border:1px solid #ddd; background:#fafafa; }
                                  .miss-card .miss-num { font-size:26px; font-weight:bold; line-height:1.1; }
                                  .miss-card .miss-lab { font-size:12px; color:#555; }
                                  .miss-card.ok   { border-left:6px solid #2e7d32; }
                                  .miss-card.warn { border-left:6px solid #ef6c00; }
                                  .miss-card.high { border-left:6px solid #c62828; }
                                  .miss-legend span { display:inline-block; padding:1px 8px; margin-right:6px; border-radius:3px; font-size:12px; }
                                "))),
                                tabsetPanel(
                                  # ---------------------------------------------------------------
                                  # 1) Overview: one summary + one Environment x Trait matrix
                                  # ---------------------------------------------------------------
                                  tabPanel(div(icon("dice-one"), "Overview", icon("arrow-right")),
                                           br(),
                                           uiOutput(ns("miss_cards")),
                                           uiOutput(ns("warnings")),
                                           h4("Percent of missing values by Environment × Trait", style = "color: #008000; font-weight: bold;"),
                                           helpText(HTML("Each cell is the % of plots without a value for that trait in that environment (values tagged as impossible in Step 1 count as missing).
                                                          The last row (<strong>ALL</strong>) is the overall % per trait and the last column is the average per environment.")),
                                           div(class = "miss-legend",
                                               span(style = "background:#ffffff; border:1px solid #ccc;", "0%"),
                                               span(style = "background:#fff3cd;", "< 10%"),
                                               span(style = "background:#ffcc80;", "10 - 30% (warning)"),
                                               span(style = "background:#ef9a9a;", "≥ 30% (high)")),
                                           br(),
                                           DT::DTOutput(ns("env_trait_matrix"))
                                  ),
                                  # ---------------------------------------------------------------
                                  # 2) Design detail: where inside the environments the gaps are
                                  # ---------------------------------------------------------------
                                  tabPanel(div(icon("dice-two"), "Design detail (optional)", icon("arrow-right")),
                                           br(),
                                           h4("Missing design information", style = "color: #008000; font-weight: bold;"),
                                           helpText("Design columns (rep, block, row, column, ...) with empty values. Records without design information can affect the Single Occurrence Analysis (SOA)."),
                                           DT::DTOutput(ns("design_table")),
                                           shinydashboard::box(width = 12, status = "success", solidHeader = TRUE, collapsible = TRUE, collapsed = TRUE,
                                                               title = "Affected records (click '+' to open)",
                                                               DT::DTOutput(ns("design_rows"))),
                                           h4("Missingness by replicate / block", style = "color: #008000; font-weight: bold;"),
                                           helpText("Only the replicate/block combinations that have missing values are shown. Use it to locate gaps inside an environment."),
                                           selectInput(ns("design_trait_sel"), "Trait", choices = NULL),
                                           DT::DTOutput(ns("design_trait_table"))
                                  ),
                                  # ---------------------------------------------------------------
                                  # 3) Decide & apply
                                  # ---------------------------------------------------------------
                                  tabPanel(div(icon("dice-three"), "Decide & apply"),
                                           br(),
                                           helpText("Choose what goes to the next steps. Everything is kept by default; items flagged as high missingness (≥ 30%) are marked with ⚠."),
                                           fluidRow(
                                             column(width = 6,
                                                    h4("Environments to keep", style = "color: #008000; font-weight: bold;"),
                                                    actionLink(ns("env_all"), "Select all"), " | ",
                                                    actionLink(ns("env_drop_high"), "Uncheck high-missingness environments"),
                                                    checkboxGroupInput(ns("keep_environments"), NULL, choices = character(0))
                                             ),
                                             column(width = 6,
                                                    h4("Traits to keep", style = "color: #008000; font-weight: bold;"),
                                                    actionLink(ns("trait_all"), "Select all"), " | ",
                                                    actionLink(ns("trait_drop_high"), "Uncheck high-missingness traits"),
                                                    checkboxGroupInput(ns("keep_traits"), NULL, choices = character(0))
                                             )
                                           ),
                                           uiOutput(ns("unphenotyped_ui")),
                                           hr(),
                                           column(width = 12, style = "background-color:grey; color: #FFFFFF",
                                                  column(width = 3, tags$div(textInput(ns("analysisIdName"), label = tags$span(
                                                    "Analysis Name (optional)", tags$i(class = "glyphicon glyphicon-info-sign", style = "color:#FFFFFF",
                                                                                       title = "An optional name for the analysis besides the timestamp if desired.")),
                                                    placeholder = "(optional name)"))),
                                                  column(width = 3,
                                                         br(),
                                                         actionButton(ns("runMissClean"), "Apply missingness decisions", icon = icon("play-circle"))
                                                  ),
                                                  column(width = 6, br(), uiOutput(ns("decision_summary")))
                                           ),
                                           textOutput(ns("outMiss"))
                                  )
                                ) # end of tabset
                       ),# end of input panel
                     )
    ) # end mainpanel
  )
}


#' qaRawApp Server Functions
#'
#' @noRd
mod_qaDataMissApp_server <- function(id, data){
  moduleServer( id, function(input, output, session){
    ns <- session$ns
    ############################################################################ clear the console
    hideAll <- reactiveValues(clearAll = TRUE)
    observeEvent(data(), {
      hideAll$clearAll <- TRUE
    })
    ############################################################################
    # show shinyWidgets until the user can use the module
    observeEvent(c(data()), {
      req(data())
      mappedColumns <- length(which(c("environment","designation","trait") %in% data()$metadata$pheno$parameter))
      if(mappedColumns == 3){
        golem::invoke_js('showid', ns('holder'))
      }else{
        golem::invoke_js('hideid', ns('holder'))
      }
    })
    
    ###########################################################################
    # warning message
    output$warningMessage <- renderUI(
      if(is.null(data())){
        HTML( as.character(div(style="color: red; font-size: 20px;", "Please retrieve or load your phenotypic data using the 'Data Retrieval' tab.")) )
      }else{ # data is there
        mappedColumns <- length(which(c("environment","designation","trait") %in% data()$metadata$pheno$parameter))
        if(mappedColumns == 3){ HTML( as.character(div(style="color: green; font-size: 20px;", "Data is complete, please proceed to inspect the options in the 'Input' tabs.")) )
        }else{HTML( as.character(div(style="color: red; font-size: 20px;", "Please make sure that you have computed the 'environment' column, and that column 'designation' and \n at least one trait have been mapped using the 'Data Retrieval' tab.")) )
        }
      }
    )
    
    #################
    ## data example loading
    observeEvent(
      input$launch,
      if(length(input$launch) > 0){
        if (input$launch) {
          shinyWidgets::ask_confirmation(
            inputId = ns("myconfirmation"),
            text = "Are you sure you want to load the example data? This will delete any data currently in the environment.",
            title = "Data replacement warning"
          )
        }
      }
    )
    observeEvent(input$myconfirmation, {
      if (isTRUE(input$myconfirmation)) {
        shinybusy::show_modal_spinner('fading-circle', text = 'Loading example...')
        ## replace tables
        tmp <- data()
        data(cgiarBase::create_getData_object())
        utils::data(DT_example, package = "cgiarPipeline")
        if(!is.null(result$data)){tmp$data <- result$data}
        if(!is.null(result$metadata)){tmp$metadata <- result$metadata}
        if(!is.null(result$modifications)){tmp$modifications <- result$modifications}
        if(!is.null(result$predictions)){tmp$predictions <- result$predictions}
        if(!is.null(result$metrics)){tmp$metrics <- result$metrics}
        if(!is.null(result$modeling)){tmp$modeling <- result$modeling}
        if(!is.null(result$status)){tmp$status <- result$status}
        data(tmp) # update data with results
        shinybusy::remove_modal_spinner()
      }else{
        shinyWidgets::updatePrettySwitch(session, "launch", value = FALSE)
      }
    }, ignoreNULL = TRUE)
    
    # Almacenar el resultado del análisis
    
    results <- reactiveVal(NULL)
    # values tagged in Step 1 that were treated as missing (trait, n)
    maskedConsistency <- reactiveVal(data.frame(trait = character(0), n = integer(0)))
    
    observeEvent(data(), {
      
      d <- data()
      
      # 1. Esperar a que existan los datos
      if (is.null(d) ||
          is.null(d$metadata) ||
          is.null(d$metadata$pheno) ||
          is.null(d$data) ||
          is.null(d$data$pheno) ) {
        #message("[INFO] Esperando datos fenotípicos completos.")
        return()
      }
      
      metaQaMiss <- d$metadata$pheno
      QaMiss <- d$data$pheno
      
      # 2. Esperar a que las estructuras sean válidas
      if (!is.data.frame(metaQaMiss) ||
          !is.data.frame(QaMiss) ||
          !all(c("parameter", "value") %in% names(metaQaMiss)) ||
          nrow(metaQaMiss) == 0 ||
          nrow(QaMiss) == 0) {
        #message("[INFO] Metadatos o fenotipos todavía incompletos.")
        return()
      }
      
      # 3. Esperar a que estén los parámetros obligatorios
      required_params <- c("environment", "designation", "trait")
      
      params_present <- unique(as.character(metaQaMiss$parameter))
      
      if (!all(required_params %in% params_present)) {
        #message("[INFO] Esperando parámetros: ",paste(setdiff(required_params, params_present), collapse = ", "))
        return()
      }
      
      # 4. Validar los nombres de columnas
      selected_cols <- as.character(metaQaMiss$value)
      
      if (anyNA(selected_cols) ||
          any(!nzchar(selected_cols)) ||
          # (the same raw column may be mapped to several parameters, e.g. row and rowDes)
          !all(selected_cols %in% names(QaMiss))) {
        #message("[INFO] Esperando a que los nombres de columnas coincidan.")
        return()
      }
      
      # 5. Preparar los datos
      trait_cols <- selected_cols[metaQaMiss$parameter == "trait"]
      #trait_cols <- input$traitMissSel
      
      if (length(trait_cols) == 0) {
        #message("[INFO] Todavía no hay traits seleccionados en los metadatos.")
        return()
      }
      
      design_vars <- as.character(
        metaQaMiss$parameter[metaQaMiss$parameter != "trait"]
      )
      
      QaMiss <- QaMiss[, selected_cols, drop = FALSE]
      
      design_idx <- metaQaMiss$parameter != "trait"
      colnames(QaMiss)[design_idx] <- design_vars

      # 5b. Values tagged as impossible in Step 1 (Data consistency) count as missing.
      #     Only the latest qaConsistency run is used (row = row index in data$pheno).
      masked <- data.frame(trait = character(0), n = integer(0))
      mods <- d$modifications$pheno
      if (is.data.frame(mods) && nrow(mods) > 0 &&
          all(c("module", "analysisId", "trait", "row") %in% names(mods))) {
        cons <- mods[mods$module == "qaConsistency", , drop = FALSE]
        if (nrow(cons) > 0) {
          # objects saved by older versions may store analysisId / row as text
          cons$analysisId <- suppressWarnings(as.numeric(as.character(cons$analysisId)))
          cons$row <- suppressWarnings(as.numeric(as.character(cons$row)))
          cons <- cons[which(cons$analysisId == max(cons$analysisId, na.rm = TRUE)), , drop = FALSE]
          cons <- cons[cons$trait %in% trait_cols &
                         cons$row >= 1 & cons$row <= nrow(QaMiss), , drop = FALSE]
          for (tr in unique(cons$trait)) {
            rr <- unique(cons$row[cons$trait == tr])
            QaMiss[rr, tr] <- NA
            masked <- rbind(masked, data.frame(trait = tr, n = length(rr)))
          }
        }
      }
      maskedConsistency(masked)

      # 6. Variables opcionales de diseño
      rep_col <- if ("rep" %in% design_vars) "rep" else NULL
      blk_col <- if ("iBlock" %in% design_vars) "iBlock" else NULL
      # field coordinates (row/col); rowDes/colDes are design factors
      row_col <- if ("row" %in% design_vars) "row" else NULL
      col_col <- if ("col" %in% design_vars) "col" else NULL
      
      # 7. Ejecutar el análisis solo cuando los datos estén listos
      res <- tryCatch({
        cgiarPipeline::run_missingness_analysis(
          data = QaMiss,
          genotype_col = "designation",
          environment_col = "environment",
          trait_cols = trait_cols,
          design_vars = design_vars,
          replicate_col = rep_col,
          block_col = blk_col,
          row_col = row_col,
          column_col = col_col
        )
      }, error = function(e) {
        #message("[ERROR] Missingness analysis: ", conditionMessage(e))
        NULL
      })
      
      # 8. Guardar únicamente un resultado válido
      if (!is.null(res)) {
        results(res)
        #message("[INFO] Análisis de missingness actualizado.")
      }
      
    }, ignoreNULL = FALSE)
    
    
    # ============================================================
    # Helpers shared by the outputs below
    # ============================================================
    missColorStyle <- function(){
      DT::styleInterval(c(0, 10 - 1e-9, 30 - 1e-9), c("#ffffff", "#fff3cd", "#ffcc80", "#ef9a9a"))
    }
    statusLabel <- function(pct){
      ifelse(is.na(pct), "", ifelse(pct >= 30, " ⚠ high", ifelse(pct >= 10, " (warning)", "")))
    }

    # Per-environment summary (average % missing across traits, n traits flagged HIGH)
    envSummary <- reactive({
      res <- results()
      et <- res$env_trait
      if (is.null(et) || !is.data.frame(et) || nrow(et) == 0) return(NULL)
      envs <- unique(as.character(et$environment))
      data.frame(
        environment = envs,
        avg_missing = sapply(envs, function(e) round(mean(et$pct_missing[et$environment == e], na.rm = TRUE), 1)),
        n_high = sapply(envs, function(e) sum(et$pct_missing[et$environment == e] >= 30, na.rm = TRUE)),
        n_traits = sapply(envs, function(e) sum(et$environment == e)),
        stringsAsFactors = FALSE
      )
    })
    # An environment is "high" when every trait in it is >= 30% missing
    highEnvs <- reactive({
      s <- envSummary(); if (is.null(s)) return(character(0))
      s$environment[s$n_high == s$n_traits]
    })
    highTraits <- reactive({
      tr <- results()$traits
      if (is.null(tr) || !is.data.frame(tr)) return(character(0))
      as.character(tr$trait[tr$pct_missing >= 30])
    })

    # ============================================================
    # 1) OVERVIEW
    # ============================================================
    output$miss_cards <- renderUI({
      res <- results()
      if (is.null(res)) return(NULL)
      tr <- res$traits
      overall <- if (is.data.frame(tr) && nrow(tr) > 0) round(100 * sum(tr$n_missing) / sum(tr$n_total), 1) else NA
      et <- res$env_trait
      nHigh <- if (is.data.frame(et)) sum(et$pct_missing >= 30, na.rm = TRUE) else 0
      nWarn <- if (is.data.frame(et)) sum(et$pct_missing >= 10 & et$pct_missing < 30, na.rm = TRUE) else 0
      nUnph <- if (is.data.frame(res$unphenotyped)) length(unique(res$unphenotyped$designation)) else 0
      nDes  <- if (is.data.frame(res$design_rows)) nrow(res$design_rows) else 0
      card <- function(cls, num, lab) div(class = paste("miss-card", cls), div(class = "miss-num", num), div(class = "miss-lab", lab))
      div(class = "miss-cards",
          card(if (is.na(overall) || overall < 10) "ok" else if (overall < 30) "warn" else "high",
               paste0(overall, "%"), "overall missing trait values"),
          card(if (nHigh > 0) "high" else if (nWarn > 0) "warn" else "ok",
               paste0(nHigh, " / ", nWarn), "Environment × Trait combinations high (≥30%) / warning (10-30%)"),
          card(if (nUnph > 0) "warn" else "ok", nUnph, "individuals without any phenotype"),
          card(if (nDes > 0) "warn" else "ok", nDes, "records with missing design information"))
    })

    output$env_trait_matrix <- DT::renderDT({
      res <- results()
      et <- res$env_trait
      if (is.null(et) || !is.data.frame(et) || nrow(et) == 0) return(NULL)
      wide <- stats::reshape(et[, c("environment", "trait", "pct_missing")], idvar = "environment",
                             timevar = "trait", direction = "wide")
      colnames(wide) <- gsub("^pct_missing\\.", "", colnames(wide))
      traitCols <- setdiff(colnames(wide), "environment")
      wide$Average <- round(rowMeans(wide[, traitCols, drop = FALSE], na.rm = TRUE), 1)
      # overall row (from the overall trait table)
      tr <- res$traits
      allRow <- as.list(stats::setNames(rep(NA_real_, ncol(wide)), colnames(wide)))
      allRow$environment <- "ALL"
      if (is.data.frame(tr)) for (t in intersect(traitCols, tr$trait)) allRow[[t]] <- round(tr$pct_missing[tr$trait == t], 1)
      allRow$Average <- round(mean(unlist(allRow[traitCols]), na.rm = TRUE), 1)
      wide <- rbind(wide, as.data.frame(allRow, check.names = FALSE, stringsAsFactors = FALSE))
      for (t in traitCols) wide[[t]] <- round(wide[[t]], 1)
      rownames(wide) <- NULL
      DT::datatable(wide, rownames = FALSE,
                    options = list(pageLength = 25, scrollX = TRUE, ordering = FALSE, dom = "tip")) |>
        DT::formatStyle(c(traitCols, "Average"), backgroundColor = missColorStyle()) |>
        DT::formatStyle("environment", target = "row",
                        fontWeight = DT::styleEqual("ALL", "bold"))
    })

    # ============================================================
    # 2) DESIGN DETAIL
    # ============================================================
    output$design_table <- DT::renderDT({
      res <- results()
      d <- res$design
      if (is.null(d) || !is.data.frame(d) || nrow(d) == 0) return(NULL)
      DT::datatable(d, rownames = FALSE, options = list(dom = "t", scrollX = TRUE)) |>
        DT::formatStyle("pct_missing", backgroundColor = missColorStyle())
    })

    output$design_rows <- DT::renderDT({
      res <- results()
      if (is.null(res) || !is.data.frame(res$design_rows) || nrow(res$design_rows) == 0) {
        return(DT::datatable(data.frame(Message = "No records with missing design information."), rownames = FALSE, options = list(dom = "t")))
      }
      DT::datatable(res$design_rows, rownames = FALSE, options = list(pageLength = 10, scrollX = TRUE))
    })

    observeEvent(results(), {
      tr <- as.character(results()$traits$trait)
      sel <- isolate(input$design_trait_sel)
      updateSelectInput(session, "design_trait_sel", choices = tr,
                        selected = if (!is.null(sel) && sel %in% tr) sel else tr[1])
    })

    output$design_trait_table <- DT::renderDT({
      res <- results()
      dt <- res$design_trait
      if (is.null(dt) || !is.data.frame(dt) || nrow(dt) == 0 || !any(c("rep", "iBlock") %in% colnames(dt))) {
        return(DT::datatable(data.frame(Message = "Replicate / block columns are not mapped, so this detail is not available."),
                             rownames = FALSE, options = list(dom = "t")))
      }
      req(input$design_trait_sel)
      dt <- dt[dt$trait == input$design_trait_sel & dt$pct_missing > 0, , drop = FALSE]
      if (nrow(dt) == 0) {
        return(DT::datatable(data.frame(Message = paste0("No missing values for ", input$design_trait_sel, " in any replicate/block.")),
                             rownames = FALSE, options = list(dom = "t")))
      }
      ord <- intersect(c("environment", "rep", "iBlock"), colnames(dt))
      dt <- dt[do.call(order, dt[ord]), setdiff(colnames(dt), "trait"), drop = FALSE]
      DT::datatable(dt, rownames = FALSE, options = list(pageLength = 10, scrollX = TRUE)) |>
        DT::formatStyle("pct_missing", backgroundColor = missColorStyle())
    })

    # ============================================================
    # Warnings (shown in the Overview)
    # ============================================================
    output$warnings <- renderUI({
      res <- results()
      if (is.null(res)) return(NULL)
      warnings <- list()
      # informative note: impossible values from Step 1 are counted as missing
      mk <- maskedConsistency()
      note <- if (is.data.frame(mk) && nrow(mk) > 0) {
        div(class = "alert alert-info", icon("circle-info"), " ",
            strong(paste(sum(mk$n), "values tagged as impossible in Step 1 are counted as missing here: ")),
            paste0(mk$trait, " (", mk$n, ")", collapse = ", "), ".")
      } else NULL
      env_info <- res$environment
      if (!is.null(env_info) && isTRUE(env_info$missing)) {
        n_missing <- env_info$n_missing
        if (is.null(n_missing) || is.na(n_missing)) n_missing <- 0
        warnings <- c(warnings, list(div(class = "alert alert-warning",
                                         strong("Environment information missing: "),
                                         paste(n_missing, "observations have no environment. G×E models will not be available."))))
      }
      if (length(highEnvs()) > 0) {
        warnings <- c(warnings, list(div(class = "alert alert-danger",
                                         strong("Environments without usable data: "),
                                         paste(highEnvs(), collapse = ", "),
                                         " (all traits ≥ 30% missing). Consider unchecking them in 'Decide & apply'.")))
      }
      if (length(highTraits()) > 0) {
        warnings <- c(warnings, list(div(class = "alert alert-danger",
                                         strong("Traits with high overall missingness: "),
                                         paste(highTraits(), collapse = ", "),
                                         ". Consider unchecking them in 'Decide & apply'.")))
      }
      if (is.data.frame(res$unphenotyped) && nrow(res$unphenotyped) > 0) {
        warnings <- c(warnings, list(div(class = "alert alert-info",
                                         strong("Unphenotyped individuals: "),
                                         paste(length(unique(res$unphenotyped$designation)),
                                               "individuals have no phenotypic observations. Decide in 'Decide & apply' whether to keep them for genomic prediction."))))
      }
      if (length(warnings) == 0) {
        return(tagList(note, div(class = "alert alert-success", strong("No major missingness issues detected. "),
                                 "You can go directly to 'Decide & apply'.")))
      }
      tagList(note, warnings)
    })

    # ============================================================
    # 3) DECIDE & APPLY
    # ============================================================
    # Environment choices (labelled with their average % missing); keeps the current selection
    observeEvent(envSummary(), {
      s <- envSummary()
      if (is.null(s)) {
        updateCheckboxGroupInput(session, "keep_environments", choices = character(0), selected = character(0))
        return()
      }
      old <- isolate(input$keep_environments)
      sel <- if (is.null(old)) s$environment else intersect(old, s$environment)
      if (length(sel) == 0) sel <- s$environment
      updateCheckboxGroupInput(session, "keep_environments",
                               choiceNames = paste0(s$environment, "  —  ", s$avg_missing, "% missing",
                                                    ifelse(s$n_high == s$n_traits, " ⚠ high", "")),
                               choiceValues = s$environment, selected = sel)
    }, ignoreNULL = FALSE)

    # Trait choices (labelled with their overall % missing); keeps the current selection
    observeEvent(results(), {
      tr <- results()$traits
      if (is.null(tr) || !is.data.frame(tr) || nrow(tr) == 0) {
        updateCheckboxGroupInput(session, "keep_traits", choices = character(0), selected = character(0))
        return()
      }
      vals <- as.character(tr$trait)
      old <- isolate(input$keep_traits)
      sel <- if (is.null(old)) vals else intersect(old, vals)
      if (length(sel) == 0) sel <- vals
      updateCheckboxGroupInput(session, "keep_traits",
                               choiceNames = paste0(vals, "  —  ", round(tr$pct_missing, 1), "% missing", statusLabel(tr$pct_missing)),
                               choiceValues = vals, selected = sel)
    }, ignoreNULL = FALSE)

    observeEvent(input$env_all, {
      s <- envSummary(); req(s)
      updateCheckboxGroupInput(session, "keep_environments", selected = s$environment)
    })
    observeEvent(input$env_drop_high, {
      updateCheckboxGroupInput(session, "keep_environments", selected = setdiff(input$keep_environments, highEnvs()))
    })
    observeEvent(input$trait_all, {
      req(results()$traits)
      updateCheckboxGroupInput(session, "keep_traits", selected = as.character(results()$traits$trait))
    })
    observeEvent(input$trait_drop_high, {
      updateCheckboxGroupInput(session, "keep_traits", selected = setdiff(input$keep_traits, highTraits()))
    })

    # Unphenotyped individuals: only shown when there are any
    output$unphenotyped_ui <- renderUI({
      res <- results()
      u <- res$unphenotyped
      if (is.null(u) || !is.data.frame(u) || nrow(u) == 0) return(NULL)
      tagList(
        h4("Unphenotyped individuals", style = "color: #008000; font-weight: bold;"),
        helpText(paste(length(unique(u$designation)),
                       "individuals have no value in any trait. If you have marker data for them, keep them for genomic prediction.")),
        checkboxInput(ns("enable_gp"), "Keep unphenotyped individuals for genomic prediction", value = isolate(isTRUE(input$enable_gp))),
        shinydashboard::box(width = 12, status = "success", solidHeader = TRUE, collapsible = TRUE, collapsed = TRUE,
                            title = "See the list (click '+' to open)",
                            DT::DTOutput(ns("unphenotyped_table")))
      )
    })
    output$unphenotyped_table <- DT::renderDT({
      u <- results()$unphenotyped
      if (is.null(u) || !is.data.frame(u) || nrow(u) == 0) return(NULL)
      DT::datatable(u, rownames = FALSE, options = list(pageLength = 10, scrollX = TRUE))
    })

    # Live summary of what will be applied
    output$decision_summary <- renderUI({
      s <- envSummary(); tr <- results()$traits
      if (is.null(s) || is.null(tr)) return(NULL)
      nE <- length(input$keep_environments); nT <- length(input$keep_traits)
      txt <- paste0("Keeping ", nE, " of ", nrow(s), " environments and ", nT, " of ", nrow(tr), " traits.")
      if (nE == 0 || nT == 0) {
        return(span(style = "color:#ffcdd2; font-weight:bold;", icon("triangle-exclamation"), " ", txt, " Select at least one environment and one trait."))
      }
      span(style = "font-weight:bold;", txt)
    })
    
    # ============================================================
    # QA Missingness: ejecutar, persistir decisiones y devolver
    # resultados al módulo padre
    # ============================================================
    
    final_results <- reactiveVal(NULL)
    
    observeEvent(input$runMissClean,{
      # --------------------------------------------------------
      # 1. Validar datos y resultados originales
      # --------------------------------------------------------
      original_data <- data()
      res <- results()
      
      if (is.null(original_data)) {
        output$outMiss <- renderPrint({
          cat(
            "Please retrieve or load your phenotypic data ",
            "using the 'Data Retrieval' tab."
          )
        })
        return()
      }
      
      if (is.null(res) || is.null(res$data)) {
        output$outMiss <- renderPrint({
          cat("No valid analysis results are available.")
        })
        return()
      }
      
      if (!is.data.frame(res$data) ||
          !"environment" %in% names(res$data)) {
        output$outMiss <- renderPrint({
          cat(
            "The analysis results must contain a valid data frame ",
            "with an environment column."
          )
        })
        return()
      }
      
      if (is.null(original_data$metadata$pheno) ||
          !is.data.frame(original_data$metadata$pheno)) {
        output$outMiss <- renderPrint({
          cat("Phenotypic metadata are missing or invalid.")
        })
        return()
      }

      if (length(input$keep_environments) == 0 || length(input$keep_traits) == 0) {
        output$outMiss <- renderPrint({
          cat("Please keep at least one environment and one trait before applying the decisions.")
        })
        return()
      }

      shinybusy::show_modal_spinner("fading-circle",text = "Processing...")
      
      tryCatch({
        
        # ------------------------------------------------------
        # 2. Capturar las decisiones confirmadas por el usuario
        # ------------------------------------------------------
        keep_envs <- as.character(
          input$keep_environments %||% character(0)
        )
        
        keep_traits_input <- as.character(
          input$keep_traits %||% character(0)
        )
        
        enable_gp <- isTRUE(input$enable_gp)
        
        # Crear una copia del objeto compartido.
        # No modificar results(), que conserva el análisis original.
        result <- original_data
        
        # Identificador de esta ejecución
        analysisId <- as.numeric(Sys.time())
        
        # ------------------------------------------------------
        # 3. Obtener los metadatos de rasgos
        # ------------------------------------------------------
        paramsPheno <- result$metadata$pheno
        
        env_values <- as.character(
          paramsPheno$value[
            paramsPheno$parameter == "environment"
          ]
        )
        
        env_values <- env_values[
          !is.na(env_values) & nzchar(env_values)
        ]
        
        envCol <- if (length(env_values) > 0) {
          env_values[1]
        } else {
          NA_character_
        }
        
        traitCols <- as.character(
          paramsPheno$value[
            paramsPheno$parameter == "trait"
          ]
        )
        
        traitCols <- unique(
          traitCols[!is.na(traitCols) & nzchar(traitCols)]
        )
        
        # ------------------------------------------------------
        # 4. Calcular la tabla final filtrada
        #    usando results(), no el objeto persistido data()
        # ------------------------------------------------------
        d <- res$data
        
        trait_cols <- intersect(
          traitCols,
          names(d)
        )
        
        keep_traits <- intersect(
          keep_traits_input,
          trait_cols
        )
        
        # Conservar únicamente los ambientes seleccionados.
        # Si no hay ambientes seleccionados, conservar cero filas.
        if (length(keep_envs) > 0) {
          d <- d[
            as.character(d$environment) %in% keep_envs,
            ,
            drop = FALSE
          ]
        } else {
          d <- d[0, , drop = FALSE]
        }
        
        # Conservar columnas de diseño y rasgos seleccionados.
        non_traits <- setdiff(
          names(d),
          trait_cols
        )
        
        selected_cols <- c(
          non_traits,
          keep_traits
        )
        
        d <- d[
          ,
          intersect(selected_cols, names(d)),
          drop = FALSE
        ]
        
        # Esta es la tabla que recibirá el módulo padre.
        filtered_data <- d
        
        # ------------------------------------------------------
        # 5. Preparar modificaciones de ambientes y rasgos
        # ------------------------------------------------------
        mydata <- result$data$pheno
        
        if (!is.data.frame(mydata)) {
          stop("The original phenotypic data are invalid.")
        }
        
        allEnvs <- if (
          length(envCol) == 1 &&
          !is.na(envCol) &&
          envCol %in% names(mydata)
        ) {
          unique(as.character(mydata[[envCol]]))
        } else {
          character(0)
        }
        
        allEnvs <- allEnvs[!is.na(allEnvs)]
        
        dropEnvs <- setdiff(
          allEnvs,
          keep_envs
        )
        
        # Registrar solamente rasgos que realmente existan
        # en los datos originales.
        traits_originales <- intersect(
          traitCols,
          names(mydata)
        )
        
        dropTraits <- setdiff(
          traits_originales,
          keep_traits
        )
        
        modList <- list()
        
        # ------------------------------------------------------
        # 5a. Ambientes eliminados: registrar todas sus filas
        #     para cada rasgo original
        # ------------------------------------------------------
        if (
          length(dropEnvs) > 0 &&
          length(envCol) == 1 &&
          !is.na(envCol) &&
          envCol %in% names(mydata)
        ) {
          for (e in dropEnvs) {
            
            rowsE <- which(
              as.character(mydata[[envCol]]) == e
            )
            
            if (length(rowsE) == 0) next
            
            for (tr in traits_originales) {
              
              modList[[paste("env", e, tr)]] <- data.frame(
                module = "qaMissing",
                analysisId = analysisId,
                trait = tr,
                reason = "dropEnvironment",
                row = rowsE,
                value = mydata[[tr]][rowsE],
                stringsAsFactors = FALSE
              )
            }
          }
        }
        
        # ------------------------------------------------------
        # 5b. Rasgos eliminados: registrar todas sus filas
        # ------------------------------------------------------
        if (length(dropTraits) > 0) {
          
          rowsAll <- seq_len(nrow(mydata))
          
          for (tr in dropTraits) {
            
            modList[[paste("trait", tr)]] <- data.frame(
              module = "qaMissing",
              analysisId = analysisId,
              trait = tr,
              reason = "dropTrait",
              row = rowsAll,
              value = mydata[[tr]],
              stringsAsFactors = FALSE
            )
          }
        }
        
        myMods <- if (length(modList) > 0) {
          do.call(rbind, modList)
        } else {
          NULL
        }
        # ------------------------------------------------------
        # 7. Persistir modificaciones en el objeto compartido
        # ------------------------------------------------------
        if (!is.null(myMods) && nrow(myMods) > 0) {
          
          result$modifications <- result$modifications %||% list()
          
          result$modifications$pheno <- rbind(
            result$modifications$pheno,
            myMods
          )
        }
        
        # ------------------------------------------------------
        # 8. Guardar las decisiones como parámetros del modelo
        # ------------------------------------------------------
        decisions <- data.frame(
          module = "qaMissing",
          analysisId = analysisId,
          trait = NA_character_,
          environment = NA_character_,
          parameter = c(
            "keepEnvironments",
            "keepTraits",
            "genomicPrediction"
          ),
          value = c(
            paste(keep_envs, collapse = ", "),
            paste(keep_traits_input, collapse = ", "),
            as.character(enable_gp)
          ),
          stringsAsFactors = FALSE
        )
        
        result$modeling <- rbind(
          result$modeling,
          decisions
        )
        
        # ------------------------------------------------------
        # 9. Registrar el estado del módulo
        # ------------------------------------------------------
        status <- data.frame(
          module = "qaMissing",
          analysisId = analysisId,
          analysisIdName = input$analysisIdName,
          stringsAsFactors = FALSE
        )
        
        result$status <- rbind(
          result$status,
          status
        )
        
        # ------------------------------------------------------
        # 10. Actualizar el objeto compartido
        # ------------------------------------------------------
        data(result)
        
        # ------------------------------------------------------
        # 11. Construir el resultado final para el módulo padre
        # ------------------------------------------------------
        final_results(
          list(
            data = filtered_data,
            
            decisions = list(
              environments = keep_envs,
              traits = keep_traits_input,
              genomic_prediction = enable_gp
            ),
            
            pipeline = res$pipeline
          )
        )
        
        # ------------------------------------------------------
        # 12. Mensaje de éxito y navegación
        # ------------------------------------------------------
        output$outMiss <- renderPrint({
          cat(
            "QA Missingness step with id:",
            as.POSIXct(
              analysisId,
              origin = "1970-01-01",
              tz = "GMT"
            ),
            "saved. Moving to the Experimental Design module."
          )
        })
        
        session$sendCustomMessage(
          "go_to_phen_tab",
          "PhenExpApp_tab"
        )
        
      }, error = function(e) {
        
        output$outMiss <- renderPrint({
          cat(
            "Error during QA Missingness processing:",
            conditionMessage(e)
          )
        })
        
      }, finally = {
        shinybusy::remove_modal_spinner()
      })
    },
    ignoreInit = TRUE
    )
    
    # ============================================================
    # Salida reactiva: mantener la interfaz del módulo
    # ============================================================
    return(
      reactive({
        final_results()
      })
    )
    
    
    
  })
}

## To be copied in the UI
# mod_qaDataMissApp_ui("qaDataMissApp_1")

## To be copied in the server
# mod_qaDataMissApp_server("qaDataMissApp_1")



    
