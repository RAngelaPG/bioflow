#' Phenotype QA/QC guided workflow (stepper)
#'
#' @description Helpers that turn the three Phenotype QA/QC modules
#' (1. Data consistency, 2. Missingness, 3. Experimental design) into a
#' strictly ordered, guided workflow. A step is unlocked only when the
#' previous step has been run on the current data (read from \code{data()$status}).
#' A step that was run before its predecessor was re-run is flagged as
#' "re-run required" and keeps the next step locked.
#'
#' @noRd

qaPhenoSteps <- data.frame(
  value  = c("PhenConsApp_tab", "PhenMissApp_tab", "PhenExpApp_tab"),
  module = c("qaConsistency", "qaMissing", "qaExpDesign"),
  title  = c("Data consistency", "Missingness", "Experimental design"),
  desc   = c("Tag impossible values (ranges & rules)",
             "Review gaps; choose environments & traits to keep",
             "Check design factors and connectivity"),
  action = c("Tag impossible values", "Apply missingness decisions", "Tag design factors"),
  where  = c("Run analysis", "Decide & apply", "Run analysis"),
  id     = c("qaDataConsistApp_1", "qaDataMissApp_1", "qaDataExpDesignApp_1"),
  stringsAsFactors = FALSE
)

#' Compute the state of each QA/QC step from the shared data object
#' @noRd
qaPhenoStepStatus <- function(d){
  hasData <- !is.null(d) && !is.null(d$metadata$pheno) &&
    all(c("environment", "designation", "trait") %in% d$metadata$pheno$parameter)
  st <- d$status
  lastRun <- function(m){
    if(is.null(st) || !is.data.frame(st) || !all(c("module", "analysisId") %in% colnames(st))) return(NA_real_)
    x <- suppressWarnings(as.numeric(st$analysisId[st$module == m]))
    x <- x[!is.na(x)]
    if(length(x) == 0) NA_real_ else max(x)
  }
  t <- vapply(qaPhenoSteps$module, lastRun, numeric(1))
  done <- logical(3); stale <- logical(3)
  done[1] <- hasData && !is.na(t[1])
  for(k in 2:3){
    ran <- !is.na(t[k])
    done[k]  <- done[k - 1] && ran && t[k] >= t[k - 1]
    stale[k] <- ran && !done[k] && done[k - 1]
  }
  unlocked <- c(TRUE, done[1], done[2])
  list(hasData = hasData, done = done, stale = stale, unlocked = unlocked, lastRun = t)
}

#' UI: stepper header + hidden tabset holding the three QA/QC modules
#' @noRd
qaPhenoWorkflow_ui <- function(){
  tagList(
    tags$head(tags$style(HTML("
      .qa-stepper { display:flex; align-items:stretch; gap:0; margin:10px 15px 6px 15px; flex-wrap:wrap; }
      .qa-step-wrap { flex:1 1 220px; display:flex; align-items:center; min-width:200px; }
      .qa-step-link, .qa-step-link:hover, .qa-step-link:focus { text-decoration:none; color:inherit; flex:1; display:block; }
      .qa-step { display:flex; align-items:center; gap:12px; padding:10px 14px; border-radius:8px;
                 border:2px solid #d9d9d9; background:#fafafa; flex:1; transition:box-shadow .15s; }
      .qa-step-link .qa-step:hover { box-shadow:0 2px 8px rgba(0,0,0,.15); cursor:pointer; }
      .qa-step-circle { width:36px; height:36px; min-width:36px; border-radius:50%; display:flex;
                        align-items:center; justify-content:center; font-weight:bold; font-size:16px;
                        background:#bdbdbd; color:#fff; }
      .qa-step-title { font-weight:bold; font-size:15px; }
      .qa-step-desc  { font-size:12px; color:#666; }
      .qa-step-status{ font-size:12px; font-weight:bold; margin-top:2px; }
      .qa-step-done   { border-color:#2e7d32; background:#f1f8f1; }
      .qa-step-done .qa-step-circle { background:#2e7d32; }
      .qa-step-done .qa-step-status { color:#2e7d32; }
      .qa-step-ready .qa-step-circle { background:#008b8b; }
      .qa-step-ready .qa-step-status { color:#008b8b; }
      .qa-step-stale  { border-color:#ef6c00; background:#fff6ec; }
      .qa-step-stale .qa-step-circle { background:#ef6c00; }
      .qa-step-stale .qa-step-status { color:#ef6c00; }
      .qa-step-locked { opacity:.55; cursor:not-allowed; }
      .qa-step-locked .qa-step-status { color:#888; }
      .qa-step-current { border-color:#008b8b; box-shadow:0 0 0 3px rgba(0,139,139,.25); }
      .qa-step-done.qa-step-current { border-color:#2e7d32; box-shadow:0 0 0 3px rgba(46,125,50,.25); }
      .qa-step-arrow { padding:0 8px; color:#9e9e9e; font-size:18px; }
      .qa-guide { margin:4px 15px 10px 15px; padding:10px 14px; border-left:5px solid #008b8b;
                  background:#eef7f7; border-radius:4px; font-size:14px; display:flex;
                  align-items:center; justify-content:space-between; gap:12px; flex-wrap:wrap; }
      .qa-guide.qa-guide-warn { border-left-color:#ef6c00; background:#fff6ec; }
      .qa-guide.qa-guide-ok   { border-left-color:#2e7d32; background:#f1f8f1; }
      .qa-guide.qa-guide-err  { border-left-color:#c62828; background:#fdeeee; }
    "))),
    uiOutput("qaPhenoStepper"),
    tabsetPanel(id = "PhenQA_tabs", type = "hidden",
                tabPanel("1) Data consistency", value = "PhenConsApp_tab", mod_qaDataConsistApp_ui("qaDataConsistApp_1")),
                tabPanel("2) Missingness", value = "PhenMissApp_tab", mod_qaDataMissApp_ui("qaDataMissApp_1")),
                tabPanel("3) Experimental Design", value = "PhenExpApp_tab", mod_qaDataExpDesignApp_ui("qaDataExpDesignApp_1"))
    )
  )
}

#' Server: render the stepper, enforce the step order and handle navigation
#' @noRd
qaPhenoWorkflow_server <- function(input, output, session, data){

  stepState <- reactive({ qaPhenoStepStatus(data()) })

  currentStep <- reactive({
    k <- match(input$PhenQA_tabs, qaPhenoSteps$value)
    if(is.na(k)) 1L else k
  })

  goToStep <- function(k){
    s <- stepState()
    if(is.na(k) || k < 1 || k > 3) return(invisible())
    if(isTRUE(s$unlocked[k])){
      # when moving to another step with data ready, open its 'Input steps' directly
      # (the 'Information' tab is still one click away)
      if(k != currentStep() && isTRUE(s$hasData)){
        updateTabsetPanel(session, paste0(qaPhenoSteps$id[k], "-tabsMain"), selected = "inputTabs")
      }
      updateTabsetPanel(session, "PhenQA_tabs", selected = qaPhenoSteps$value[k])
    }else{
      showNotification(
        paste0("Step ", k, " (", qaPhenoSteps$title[k], ") is locked. Please complete step ",
               k - 1, " (", qaPhenoSteps$title[k - 1], ") first."),
        type = "warning", duration = 6
      )
    }
  }

  # clicks on the stepper / "continue" buttons / automatic navigation sent by the modules
  observeEvent(input$qaPhenoGoTo, {
    goToStep(match(input$qaPhenoGoTo, qaPhenoSteps$value))
  })

  # if the data changes (new data, example loaded, old analysis retrieved) and the
  # visible step becomes locked, send the user back to the furthest unlocked step
  observeEvent(stepState(), {
    s <- stepState()
    k <- currentStep()
    if(!isTRUE(s$unlocked[k])){
      updateTabsetPanel(session, "PhenQA_tabs", selected = qaPhenoSteps$value[max(which(s$unlocked))])
    }
  })

  jsGo <- function(k) sprintf("Shiny.setInputValue('qaPhenoGoTo', '%s', {priority: 'event'}); return false;", qaPhenoSteps$value[k])

  output$qaPhenoStepper <- renderUI({
    s <- stepState()
    cur <- currentStep()

    items <- list()
    for(k in 1:3){
      state <- if(s$done[k]) "done" else if(s$stale[k]) "stale" else if(s$unlocked[k]) "ready" else "locked"
      circle <- switch(state, done = icon("check"), stale = icon("rotate"), locked = icon("lock"), ready = as.character(k))
      statusTxt <- switch(state,
                          done   = "Completed",
                          stale  = paste0("Re-run required (step ", k - 1, " changed)"),
                          ready  = if(k == cur) "In progress" else "Ready to run",
                          locked = paste0("Locked - complete step ", k - 1, " first"))
      card <- div(class = paste("qa-step", paste0("qa-step-", state), if(k == cur) "qa-step-current"),
                  title = if(state == "locked") paste0("Complete step ", k - 1, " to unlock") else paste0("Go to step ", k),
                  div(class = "qa-step-circle", circle),
                  div(div(class = "qa-step-title", paste0("Step ", k, ". ", qaPhenoSteps$title[k])),
                      div(class = "qa-step-desc", qaPhenoSteps$desc[k]),
                      div(class = "qa-step-status", statusTxt)))
      if(state != "locked") card <- tags$a(href = "#", class = "qa-step-link", onclick = jsGo(k), card)
      items[[length(items) + 1]] <- div(class = "qa-step-wrap", card,
                                        if(k < 3) span(class = "qa-step-arrow", icon("chevron-right")))
    }

    # guidance message for the visible step
    nextBtn <- function(k) tags$button(class = "btn btn-success btn-sm", onclick = jsGo(k),
                                       HTML(paste0("Continue to step ", k, ": ", qaPhenoSteps$title[k], " &rarr;")))
    act <- qaPhenoSteps$action[cur]
    guide <- if(!s$hasData){
      list(cls = "qa-guide-err", msg = "No phenotypic data ready. Retrieve or load your data (and map 'environment', 'designation' and at least one trait) in the 'Data Retrieval' tab before starting.", btn = NULL)
    }else if(!s$done[1] && any(c("qaRaw", "qaFilter", "qaDesign", "qaConsist") %in% data()$status$module)){
      list(cls = "qa-guide-warn", msg = paste0("This object has Phenotype QA/QC results from a previous version of bioflow (",
                                               paste(intersect(c("qaRaw", "qaFilter", "qaDesign", "qaConsist"), data()$status$module), collapse = ", "),
                                               "). You can continue directly with 'Single Occurrence Analysis > Model-Based QA/QC' using those stamps, or redo the three steps here."), btn = NULL)
    }else if(all(s$done)){
      list(cls = "qa-guide-ok", msg = "All three QA/QC steps are completed. You can download the dashboard in Step 3 > 'Output tabs', or continue to the analysis modules.", btn = NULL)
    }else if(s$stale[cur]){
      list(cls = "qa-guide-warn", msg = paste0("Step ", cur - 1, " was re-run after this step. Please run this step again ('Input steps' > '", qaPhenoSteps$where[cur], "' > '", act, "') so the results stay consistent."), btn = NULL)
    }else if(s$done[cur] && cur < 3){
      list(cls = "qa-guide-ok", msg = paste0("Step ", cur, " is completed. You can adjust and re-run it, or continue to the next step."), btn = nextBtn(cur + 1))
    }else if(s$done[cur]){
      list(cls = "qa-guide-ok", msg = "Step 3 is completed.", btn = NULL)
    }else{
      extra <- switch(cur,
                      " If no impossible values are found the step is still marked as completed.",
                      " Start with the 'Overview'; 'Design detail' is optional.",
                      " The combined dashboard of the three steps will be available in 'Output tabs'.")
      list(cls = "", msg = paste0("Step ", cur, " of 3: review the options in 'Input steps', then go to '", qaPhenoSteps$where[cur], "' and click '", act, "'.", extra), btn = NULL)
    }

    tagList(
      div(class = "qa-stepper", items),
      div(class = paste("qa-guide", guide$cls), span(icon("circle-info"), " ", guide$msg), guide$btn)
    )
  })
}
