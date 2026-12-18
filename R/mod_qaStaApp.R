#' qaStaApp UI Function
#'
#' @description A shiny Module.
#'
#' @param id,input,output,session Internal parameters for {shiny}.
#'
#' @noRd
#'
#' @importFrom shiny NS tagList
mod_qaStaApp_ui <- function(id){
  ns <- NS(id)
  tagList(

    tags$br(),
    # input <- list(traitOutqPheno="YLD_TON-residual",traitLBOutqPheno=-4,traitUBOutqPheno=4,outlierCoefOutqPheno=2.5, outlierCoefOutqFont=12 )

    shiny::mainPanel(width = 12,
                     tabsetPanel( id=ns("tabsMain"), #width=9,
                       type = "tabs",
                       tabPanel(div(icon("book"), "Information") ,
                                br(),
                                column(width=6,   #style = "height:660px; overflow-y: scroll;overflow-x: scroll;",
                                       tags$body(
                                         h1(strong(span("Model-Based Outlier Detection Module", style="color:darkcyan"))),
                                         h2(strong("Data Status (wait to be displayed):")),
                                         uiOutput(ns("warningMessage")),

                                         tags$br(),
                                         # column(width=3, tags$br(),
                                         shinyWidgets::prettySwitch( inputId = ns('launch'), label = "Load example dataset", status = "success"),
                                         # ),
                                         tags$br(),
                                         img(src = "www/qaSta.png", height = 200, width = 470), # add an image
                                       )
                                ),
                                column(width=6,   #style = "height:660px; overflow-y: scroll;overflow-x: scroll;",
                                       h2(strong("Details")),
                                       p("The genetic evaluation approach we use known as 'two-step' first analyze trait by trait and occurrence by occurrence
                                          to remove the spatial noise from experiments using experimental factors like blocking and spatial coordinates.
                                          This option aims to allow users to select model-based outliers.
                                          Each occurrence is one level of the environment
                              column (defined when the user matches the expected columns to columns present in the initial phenotypic input file).
                              Genotype is fitted as both, fixed and random. The user defines which should be returned in the predictions table.
                              By default genotype (designation column) predictions and their standard errors are returned.
                                The way the options are used is the following:"),
                                       p(strong("Genetic evaluation unit.-")," One or more of the following; designation, mother, father to indicate which column(s) should be considered the unit of genetic evaluation to compute BLUEs or BLUPs in the single occurrence analysis step."),
                                       p(strong("Traits to analyze.-")," Traits to be analyzed. If no design factors can be fitted simple means are taken."),
                                       p(strong("Covariates.-"),"Columns to be fitted as as additional fixed effect covariates in each occurrence."),
                                       p(strong("Additional settings.-")),
                                       p(strong("Type of estimate.-")," Whether BLUEs or BLUPs should be stored for the second stage."),
                                       p(strong("Number of iterations.-")," Maximum number of restricted maximum likelihood iterations to be run for each occurrence-trait combination."),
                                       p(strong("Print logs.-")," Whether the logs of the run should be printed in the screen or not."),
                                       p(strong("Note.-")," A design-agnostic spatial design is carried. That means, all the spatial-related factors will be fitted if pertinent.
                                When the field coordinates (row and col) are mapped, the residual follows a separable first-order autoregressive model on rows and columns,
                                AR1(row) x AR1(col), whose correlations are estimated by REML (sommer). It needs at least 3 rows and 3 columns and one plot per position;
                                otherwise an independent residual is used. The design factors are fitted as random effects following these rules: 1) rowDes / colDes if they have
                                3 or more levels, 2) Reps if they have 2 or more levels, 3) Block (Sub-block) if it has 4 or more levels. "),
                                       h2(strong("References")),
                                       p("Velazco, J. G., Rodriguez-Alvarez, M. X., Boer, M. P., Jordan, D. R., Eilers, P. H., Malosetti, M., & Van Eeuwijk, F. A. (2017).
                                Modelling spatial trends in sorghum breeding field trials using a two-dimensional P-spline mixed model. Theoretical and Applied
                                Genetics, 130, 1375-1392."),
                                       p("Rodriguez-Alvarez, M. X., Boer, M. P., van Eeuwijk, F. A., & Eilers, P. H. (2018). Correcting for spatial heterogeneity in plant
                                breeding experiments with P-splines. Spatial Statistics, 23, 52-71."),
                                       p("Gilmour, A. R., Cullis, B. R., & Verbyla, A. P. (1997). Accounting for natural and extraneous variation in the analysis of field experiments.
                                Journal of Agricultural, Biological, and Environmental Statistics, 2, 269-293."),
                                       h2(strong("Software used")),
                                       p("R Core Team (2021). R: A language and environment for statistical computing. R Foundation for Statistical Computing,
                                Vienna, Austria. URL https://www.R-project.org/."),
                                       p("Covarrubias-Pazaran G. (2016). Genome assisted prediction of quantitative traits using the R package sommer. PLoS ONE 11(6): 1-15."),
                                ),
                       ),
                       tabPanel(div(icon("arrow-right-to-bracket"), "Input steps"),
                                tabsetPanel(id=ns("tabInput"),
									tabPanel(value="tabsInputStamp",title=div(icon("dice-one"), "Pick QA-stamp(s)", icon("arrow-right") ) , #icon = icon("dice-one"),
                                                          br(),
                                                          column(width=12,style = "background-color:grey; color: #FFFFFF",
                                                                 column(width=8,
                                                                        selectInput(ns("version2qSta"),
                                                                                    label = tags$span(
                                                                                      "Pheno-modification stamp(s) to apply to the data",
                                                                                      tags$i(
                                                                                        class = "glyphicon glyphicon-info-sign",
                                                                                        style = "color:#FFFFFF",
                                                                                        title = "Analysis ID(s) from QA modifications that should be applied in the Outlier detection."
                                                                                      )
                                                                                    ),
                                                                                    choices = NULL, multiple = TRUE),
                                                                 ),

                                                          ),
                                                          column(width=12),
                                                          shinydashboard::box(width = 12, status = "success",solidHeader=TRUE,collapsible = TRUE, collapsed = TRUE, title = "Visual aid (click on the '+' symbol on the right to open)",
                                                                              column(width=12,
                                                                                     hr(style = "border-top: 3px solid #4c4c4c;"),
                                                                                     h5(strong(span("The visualizations of the input-data located below will not affect your analysis but may help you pick the right input-parameters to be specified in the grey boxes above.", style="color:green"))),
                                                                                     hr(style = "border-top: 3px solid #4c4c4c;"),
                                                                              ),
                                                                              column( width=12, shiny::plotOutput(ns("plotTimeStamps")) ),
                                                                              DT::DTOutput(ns("statusSta")), # modeling table
                                                                              DT::DTOutput(ns("phenoSta")),
                                                          ),
                                                 ),##Finish pick stamp
                                  tabPanel(div(icon("dice-two"), "Pick trait(s)", icon("arrow-right") ), value = "PickParms",# icon = icon("dice-one"),
                                           br(),
                                           column(width=12, style = "background-color:grey; color: #FFFFFF",
                                                  column(width=4, selectInput(ns("traitOutqPhenoMultiple"), "Trait(s) to QA",
                                                                tags$i(
                                                                  class = "glyphicon glyphicon-info-sign",
                                                                  style = "color:#FFFFFF",
                                                                  title = "Trait(s) that should be used as fixed effect covariate. Only to be used if a field correction besides the spatial model is needed."
                                                                ), choices = NULL, multiple = TRUE)
                                                  ),
                                                  column(width=4,
                                                         selectInput(ns("fixedTermqaSta2"),
                                                                     label = tags$span(
                                                                       "Covariable(s) (optional)",
                                                                       tags$i(
                                                                         class = "glyphicon glyphicon-info-sign",
                                                                         style = "color:#FFFFFF",
                                                                         title = "Numeric trait(s) fitted as fixed effect covariates (e.g. stand count). In every occurrence each covariate is tested with a Wald test in the genotype-fixed model and kept only if its p-value is below the threshold; the decision and the p-value are shown in the report. The same covariates are used to detect outliers."
                                                                       )
                                                                     ),
                                                                     choices = NULL, multiple = TRUE),
                                                         numericInput(ns("covPvalueQaMb"),
                                                                      label = tags$span("Covariate p-value threshold",
                                                                                        tags$i(class = "glyphicon glyphicon-info-sign", style = "color:#FFFFFF",
                                                                                               title = "A covariate is kept in an occurrence when its Wald test p-value is below this value.")),
                                                                      value = 0.05, min = 0.0001, max = 1, step = 0.01),
                                                         tags$div(style = "font-size:12px; color:#ffe082;",
                                                                  icon("triangle-exclamation"),
                                                                  " Use only covariates that are NOT affected by the genotype (e.g. stand count, damage by an external event). Correcting for traits that depend on the genotype (flowering time, plant height) removes part of the genetic signal.")
                                                  ),
                                                  # column(width = 12, style = "background-color:grey; color: #FFFFFF",
                                                  tags$br(),
                                                  shinydashboard::box(width = 4, style = "color: #000000",status = "success",solidHeader=FALSE,collapsible = TRUE, collapsed = TRUE, title = "Alternative response distributions...",
                                                                      p(span("The Normal distribution is assumed as default for all traits. If you wish to specify a different trait distribution for a given trait double click in the cell corresponding for the trait by distribution combination and make it a '1'.", style="color:black")),
                                                                      DT::DTOutput(ns("traitDistqaSta")),
                                                  ),
                                                  
                                           ),
                                           #column(width=3, numericInput(ns("outlierCoefOutqPheno"), label = "IQR coefficient", value = 5) ),
                                           column(width=12),
                                           shinydashboard::box(width = 12, status = "success",solidHeader=TRUE,collapsible = TRUE, collapsed = FALSE, title = "Visual aid (click on the '+' symbol on the right to open)",
                                                                      column(width=12,
                                                                             hr(style = "border-top: 3px solid #4c4c4c;"),
                                                                             h5(strong(span("The visualizations of the input-data located below will not affect your analysis but may help you pick the right input-parameters to be specified in the grey boxes above.", style="color:green"))),
                                                                             hr(style = "border-top: 3px solid #4c4c4c;"),
                                                                      ),
                                                                      tags$span(id = ns('holder1'),
                                                                                column(width=9, selectInput(ns("trait3Sta"), "Trait to visualize", choices = NULL, multiple = FALSE) ),
                                                                                # column(width=3, checkboxInput(ns("checkbox"), label = "Include x-axis labels", value = TRUE) ),
                                                                                column(width=3, numericInput(ns("transparency"),"Plot transparency",value=0.5, min=0, max=1, step=0.1) ),
                                                                                column(width=12, plotly::plotlyOutput(ns("plotPredictionsCleanOut"))  ), 
                                                                                column(width=12, plotly::plotlyOutput(ns("plotFieldGrid"))  ),
																				column(width=6,selectInput(ns("correlationType"),label = "Correlation Method:",choices = c("spearman","pearson","kendall") )),
                                                                                column(width=12, plotly::plotlyOutput(ns("plotCorrTrait"))  ),
                                                                      ),
                                                  ),
                                  ),#finish picktraits
									tabPanel(value="tabsInputEffectsqa", title=div(icon("dice-three"), "Pick effect(s)", icon("arrow-right") ) , #icon = icon("dice-three"),
									         br(),
									         column(width=12, style = "background-color:grey; color: #FFFFFF" ,
									                column(width=2,
									                       selectInput(ns("genoUnitOutqP"),
									                                   label = tags$span(
									                                     "Genetic evaluation unit(s)",
									                                     tags$i(
									                                       class = "glyphicon glyphicon-info-sign",
									                                       style = "color:#FFFFFF",
									                                       title = "Depending on the crop this selection can be males and females for progeny-testing models (e.g., GCA), or designation for per-se performance models. "
									                                     )
									                                   ),
									                                   choices = NULL, multiple = TRUE),
									                       radioButtons(ns("outMethodQaMb"),
									                                    label = tags$span(
									                                      "Outlier rule",
									                                      tags$i(
									                                        class = "glyphicon glyphicon-info-sign",
									                                        style = "color:#FFFFFF",
									                                        title = "2 of 3 criteria: Cook > 4/N, |studentized residual| > 3.5, leverage > 2p/N. BH-MADR: Bonferroni-Holm test (alpha = 0.05 per trait x occurrence) on residuals standardized with the median absolute deviation (Bernal-Vasquez, Utz & Piepho, 2016). Both flags are shown in the residual table so you can compare them."
									                                      )
									                                    ),
									                                    choices = c("2 of 3 criteria" = "criteria", "BH-MADR" = "bhmadr"),
									                                    selected = "criteria")
									                ),
									                column(width=2,br(),actionButton(ns("runONE"), "Calculate Residuals", icon = icon("play-circle")),br()),	  
									                uiOutput(ns("outStaRes2")),
									                column( width=8,
									                        br(),
									                        shinydashboard::box(width = 12, style = "color: #000000",status = "success",solidHeader=FALSE,collapsible = TRUE, collapsed = TRUE, title = "Additional run settings (optional)...",
									                                            selectInput(ns("genoAsFixedSta"),
									                                                        label = tags$span(
									                                                          "Estimate type",
									                                                          tags$i(
									                                                            class = "glyphicon glyphicon-info-sign",
									                                                            style = "color:#FFFFFF",
									                                                            title = "Because the expectation is two use the two-stage approach, BLUEs are the default (designation is fitted as fixed). Only use BLUPs (designation is fitted as random) if you are planning to use the results directly to take a selection decision. "
									                                                          )
									                                                        ),
									                                                        choices=list("BLUEs"=TRUE,"BLUPs"=FALSE),selected=TRUE),
									                                            numericInput(ns("maxitSta"),
									                                                         label = tags$span(
									                                                           "Number of iterations",
									                                                           tags$i(
									                                                             class = "glyphicon glyphicon-info-sign",
									                                                             style = "color:#FFFFFF",
									                                                             title = "Restricted Maximum Likelihood requires certain number of iterations to converge to optimal values in variance components. The default reflects rules of thumb but it may finish earlier."
									                                                           )
									                                                         ),
									                                                         value=35),
									                                            selectInput(ns("verboseSta"),"Print log file?",choices=list("Yes"=TRUE,"No"=FALSE),selected=FALSE)
									                        ),
									                ),
									                
									         ),
									         column(width=12),
									         shinydashboard::box(width = 12, status = "success",solidHeader=TRUE,collapsible = TRUE, collapsed = TRUE, title = "Visual aid (click on the '+' symbol on the right to open)",
									                             column(width=12,
									                                    hr(style = "border-top: 3px solid #4c4c4c;"),
									                                    h5(strong(span("The visualizations of the input-data located below will not affect your analysis but may help you pick the right input-parameters to be specified in the grey boxes above.", style="color:green"))),
									                                    hr(style = "border-top: 3px solid #4c4c4c;"),
									                             ),
									                             tags$span(id = ns('holder2'),
									                                       selectInput(ns("feature"), "Summarize evaluation units by:", choices = NULL, multiple = FALSE),
									                                       DT::DTOutput(ns("summariesSta")), # genetic evaluation units
									                                       DT::dataTableOutput(ns("dtFieldTraC")), # design units
									                             ),
									         ),
									),
									#finish#ffects
                                  tabPanel(div(icon("dice-four"), "Residual analysis", icon("arrow-right") ), value = "ResAna",
                                     column(width=12, br(), uiOutput(ns("resStatus"))),
                                     column(width=12, DT::DTOutput(ns("resSummary")), br()),
                                     column(width=12,uiOutput(ns("warnRes"))),
									       shinydashboard::box(width = 12, status = "success",solidHeader=TRUE,collapsible = TRUE, collapsed = TRUE, title = "HELP!! (click on the '+' symbol on the right to open)",
                                                               column(width=12,
                                                                      hr(style = "border-top: 3px solid #4c4c4c;"),
                                                                      h5(strong(span("The following are graphical examples of classic patterns when analyzing model residuals, indicating that the data or model needs revision.", style="color:green"))),
                                                                      hr(style = "border-top: 3px solid #4c4c4c;"),
                                                               ),
                                                               column(width=12,
																	  selectInput(ns("diagnostic_example"),"Example:",choices = c("Nonlinearity","Heteroscedasticity","Outliers","High CookD","High Leverage", "NonNormality","Groups")),
																	  uiOutput(ns("diagnostic_image"))
															   )
															),
                                           shinydashboard::box(width = 12, status = "success",solidHeader=TRUE,collapsible = TRUE, collapsed = FALSE, title = "Visual aid (click on the '+' symbol on the right to open)",
                                                               column(width=12,
                                                                      hr(style = "border-top: 3px solid #4c4c4c;"),
                                                                      h5(strong(span("The visualizations of the input-data located below are interactive to select outliers based on residual analysis", style="color:green"))),
                                                                      hr(style = "border-top: 3px solid #4c4c4c;"),
                                                               ),
                                                               column(width=12,
                                                                      p(span("Residuals come from the same type of model as the Single Occurrence Analysis (SOA): genotype as fixed effect (random when most entries are unreplicated), design factors (rep, iBlock, rowDes, colDes, trial) as random when they have enough levels, and an AR1(row) x AR1(col) residual on the field coordinates when available (independent residual otherwise). With the AR1 residual, the part of each residual predicted by its neighbours is removed before testing, so a field trend is not taken as an outlier.
                                                                              An observation is flagged as 'outlier' when at least 2 of 3 criteria are met: Cook's distance > 4/N, |studentized residual| > 3.5, leverage > 2p/N.
                                                                              Alternatively (option 'Outlier rule' in 'Pick effect(s)') BH-MADR flags residuals that are significant in a Bonferroni-Holm test (alpha = 0.05) after standardizing them with the median absolute deviation. The columns 'flagCriteria' and 'flagBHMADR' show both rules for every plot, so they can be compared.
                                                                              The detection is repeated a second time without the first outliers ('pass' column) to find outliers that were hidden by them.
                                                                              To change a decision, double click the cell in the 'outlier (editable)' column and type GOOD or outlier; the final decision is shown in 'outlierFinal'.", style="color:black")),
                                                                      column(width=4, selectInput(ns("traitOutqPheno2"), "Trait to visualize", choices = NULL, multiple = FALSE)),
                                                                      column(width=4, selectInput(ns("EnvOutqPheno2"), "Environment to visualize", choices = NULL, multiple = FALSE)),
																	  #column(width=4, numericInput(ns("thrCook"),"Cook's Distances threshold",value=0.5, min=0, max=1, step=0.1) ),
                                                                      column(width=12, uiOutput(ns("resModelInfo"))),
                                                                      column(width=12,DT::DTOutput(ns("ResOut"))),
																	  br(),
																	  br(),
																	  column(width=12, plotly::plotlyOutput(ns("plotResidual"),height = "800px" ) ),
                                                                      column(width=12, br(),
                                                                             h4("Variogram of the residuals", style = "color: #008000; font-weight: bold;"),
                                                                             helpText("Sample semivariogram of the residuals of the selected trait x occurrence over the field coordinates (row/col), without the plots tagged as outliers.
                                                                                       A flat surface means that no spatial pattern is left; a surface that keeps increasing with the distance indicates a trend in the field that the model did not capture."),
                                                                             plotly::plotlyOutput(ns("plotVariogram"), height = "600px"))
                                                               ),
															   textOutput(ns("outSta")),
                                           ),
                                  ),#finish panel residual
                                  tabPanel("Run analysis", icon = icon("dice-five"),
                                           br(),
                                           column(width=12,style = "background-color:grey; color: #FFFFFF",
                                                  column(width=3, tags$div(textInput(ns("analysisIdName"), label = tags$span(
                                                    "Analysis Name (optional)", tags$i( class = "glyphicon glyphicon-info-sign", style = "color:#FFFFFF",
                                                                                        title = "An optional name for the analysis besides the timestamp if desired.") ), #width = "100%",
                                                    placeholder = "(optional name)") ) ),
                                                  column(width=3,
                                                         br(),
                                                         actionButton(ns("runQaMb"), "Tag outliers", icon = icon("play-circle")),
                                                         br(),
                                                  )
                                           ),
                                           column(width=12, br(), uiOutput(ns("runSummaryQaMb"))),
                                           textOutput(ns("outQaMb")),
                                  ),
                                ) # end of tabset
                       ),# end of input panel
                       tabPanel(div(icon("arrow-right-from-bracket"), "Output tabs" ) , value = "outputTabs",
                                tabsetPanel(
                                  tabPanel("Dashboard", icon = icon("file-image"),
                                           br(),
                                           textOutput(ns("outQaMb2")),
                                           br(),
                                           downloadButton(ns("downloadReportQaPheno"), "Download dashboard"),
                                           br(),
                                           uiOutput(ns('reportQaPheno'))
                                  ),
                                ),
                       ), # end of output panel
                     )) # end mainpanel


  )
}

#' qaStaApp Server Functions
#'
#' @noRd
mod_qaStaApp_server <- function(id, data){
  moduleServer( id, function(input, output, session){
    ns <- session$ns

    ############################################################################
    # Phenotype QA/QC modules of previous bioflow versions (main branch):
    # qaRaw = Phenotype QA/QC (IQR outliers), qaFilter = Trial filtering,
    # qaDesign = Design filtering, qaConsist = Consistency filtering.
    qaLegacyModules <- c("qaRaw", "qaFilter", "qaDesign", "qaConsist")
    qaLegacyLabels  <- c(qaRaw = "Phenotype QA/QC", qaFilter = "Trial filtering",
                         qaDesign = "Design filtering", qaConsist = "Consistency filtering")
    ############################################################################
    # Set to NA only the trait values modified under the selected stamp(s).
    maskMods <- function(mydata, cleaning){
      if(is.null(cleaning) || !is.data.frame(cleaning) || nrow(cleaning) == 0) return(mydata)
      for(tr in intersect(unique(as.character(cleaning$trait)), colnames(mydata))){
        rr <- suppressWarnings(as.numeric(cleaning$row[cleaning$trait == tr]))
        rr <- rr[!is.na(rr) & rr >= 1 & rr <= nrow(mydata)]
        if(length(rr) > 0) mydata[rr, tr] <- NA
      }
      mydata
    }
    stampMods <- function(obj, ids){
      m <- obj$modifications$pheno
      if(is.null(m) || !is.data.frame(m)) return(NULL)
      m[which(as.character(m$analysisId) %in% as.character(as.numeric(ids))), , drop = FALSE]
    }
    # Plots that still have data after applying the stamp: modified values are set to NA
    # per trait and a plot is kept when at least one trait (the selected ones, or all)
    # still has a value. Before, every modified row was blanked completely; when a trait
    # had been dropped in Missingness (all rows modified) the table ended up empty and
    # aggregate() failed with "no rows to aggregate".
    usablePheno <- function(pheno, obj){
      traits <- if(length(input$traitOutqPhenoMultiple) > 0) input$traitOutqPhenoMultiple else
        obj$metadata$pheno$value[obj$metadata$pheno$parameter == "trait"]
      m <- maskMods(pheno, stampMods(obj, input$version2qSta))
      traits <- intersect(traits, colnames(m))
      if(length(traits) == 0) return(m)
      m[rowSums(!is.na(m[, traits, drop = FALSE])) > 0, , drop = FALSE]
    }
    ############################################################################ clear the console
    hideAll <- reactiveValues(clearAll = TRUE)
    observeEvent(data(), {
      hideAll$clearAll <- TRUE
    })
    ############################################################################
    # warning message
    output$warningMessage <- renderUI(
      if(is.null(data())){
        HTML( as.character(div(style="color: red; font-size: 20px;", "Please retrieve or load your phenotypic data using the 'Data' tab.")) )
      }else{ # data is there
        mappedColumns <- length(which(c("environment","designation","trait") %in% data()$metadata$pheno$parameter))
        if(mappedColumns == 3){
          if("qaExpDesign" %in% data()$status$module){
            HTML( as.character(div(style="color: green; font-size: 20px;", "Data is complete, please proceed to identify outliers specifying your input parameters under the 'Input' tabs.")) )
          }else if(any(qaLegacyModules %in% data()$status$module)){
            HTML( as.character(div(style="color: #b26a00; font-size: 20px;",
                                   "This object has Phenotype QA/QC results from a previous version of bioflow (",
                                   paste(intersect(qaLegacyModules, data()$status$module), collapse = ", "),
                                   "). You can use those stamps here (select them in 'Pick QA-stamp(s)'), or redo the three Phenotype QA/QC steps.")) )
          }else{HTML( as.character(div(style="color: red; font-size: 20px;", "Please perform the Phenotype QA/QC analysis before performing the QA model-based outlier detection.")) ) }
        }else{HTML( as.character(div(style="color: red; font-size: 20px;", "Please make sure that you have computed the 'environment' column, and that column 'designation' and \n at least one trait have been mapped using the 'Data Retrieval' tab.")) )}
      }
    )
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
	
	#pick stamp
	observeEvent(c(data()), {
      req(data())
      dtSta <- data()$status
      # status is NULL until a QA step has been run; guard against it so this
      # eager observer never crashes (NULL[idx, ] -> "incorrect number of dimensions").
      req(is.data.frame(dtSta), nrow(dtSta) > 0)
      # The Experimental Design stamp consolidates the Missingness + Consistency +
      # Experimental Design modifications of the current Phenotype QA/QC. Stamps made
      # with the Phenotype QA/QC of previous bioflow versions are also offered so those
      # objects can continue to the Model-Based QA/QC.
      dtSta <- dtSta[which(dtSta$module %in% c("qaExpDesign", qaLegacyModules)), , drop = FALSE]
      dtSta <- dtSta[!duplicated(dtSta$analysisId), , drop = FALSE]
      idsSta <- dtSta$analysisId
      if(length(idsSta) > 0){
        stamp <- as.character(as.POSIXct(as.numeric(idsSta), origin="1970-01-01", tz="GMT"))
        lab <- ifelse(dtSta$module == "qaExpDesign", "Phenotype QA/QC",
                      paste0("previous version: ", qaLegacyLabels[as.character(dtSta$module)]))
        if("analysisIdName" %in% colnames(dtSta)){
          nm <- ifelse(is.na(dtSta$analysisIdName) | dtSta$analysisIdName == "",
                       stamp, paste(dtSta$analysisIdName, stamp, sep = " - "))
        }else{
          nm <- stamp
        }
        names(idsSta) <- paste0(nm, " [", lab, "]")
      }
      # pre-select: the latest current stamp; for objects of previous versions, the latest
      # stamp of each legacy QA module (they are complementary, e.g. outliers + design edits)
      sel <- isolate(input$version2qSta)
      if(!(length(sel) > 0 && all(sel %in% idsSta))){
        if(any(dtSta$module == "qaExpDesign")){
          sel <- idsSta[max(which(dtSta$module == "qaExpDesign"))]
        }else if(length(idsSta) > 0){
          sel <- unname(unlist(lapply(split(seq_along(idsSta), dtSta$module), function(k) idsSta[max(k)])))
        }else sel <- NULL
      }
      updateSelectInput(session, "version2qSta", choices = idsSta, selected = sel)
    })
	
	
	observeEvent(c(data(),input$version2qSta), {
      req(data())
      req(input$version2qSta)
      # req(input$genoUnitOutqP)
      obj <- data()
      mods <- obj$modifications$pheno
      traitsQaMb <- obj$metadata$pheno
      traitsQaMb <- traitsQaMb$value[which(traitsQaMb$parameter=="trait")]
      if(!is.null(mods)){
        mods <- mods[which(mods$module %in% c("qaMissing","qaConsistency","qaExpDesign") &
                             mods$analysisId %in% input$version2qSta), , drop = FALSE]
        dT<-which(mods$reason=="dropTrait")
        if(length(dT)!=0){
          mods<-mods[dT,]
          mods <- unique(mods$trait)
          traitsQaMb<-c(setdiff(traitsQaMb, mods), setdiff(mods, traitsQaMb))
        }
      }
      # fallback: if the selected stamp(s) carry no trait-level modifications,
      # offer every mapped trait so the user can still run the model-based QA.
      if(length(traitsQaMb) == 0){
        traitsQaMb <- unique(obj$metadata$pheno[obj$metadata$pheno$parameter == "trait", "value"])
      }
      updateSelectInput(session, "traitOutqPhenoMultiple", choices = traitsQaMb, selected = NULL)
      updateSelectInput(session, "trait3Sta", choices = traitsQaMb)
    })
  
   observeEvent(c(data(),input$version2qSta,input$traitOutqPhenoMultiple), {
      req(data())
      req(input$version2qSta)
      req(input$traitOutqPhenoMultiple)
      dtSta <- data()
      ped <- dtSta$data$pedigree
      genetic.evaluation <- "designation"
      if(is.data.frame(ped) && nrow(ped) > 0 && !is.null(dtSta$metadata$pedigree)){
        colnames(ped) <- cgiarBase::replaceValues(colnames(ped),dtSta$metadata$pedigree$value, dtSta$metadata$pedigree$parameter)
        checkUnits <- apply(ped[,intersect(colnames(ped),c("designation", "mother","father")), drop=FALSE], 2, function(f){length(unique(f))})
        genetic.evaluation <- unique(c("designation", names(which(checkUnits > 1))))
      }
      # genetic.evaluation <- c("designation", "mother","father")
      updateSelectInput(session, "genoUnitOutqP",choices = genetic.evaluation, selected = "designation")
    })
     
    ## render timestamps flow
    output$plotTimeStamps <- shiny::renderPlot({
      req(data()) # req(input$version2qSta)
      xx <- data()$status;  yy <- data()$modeling # xx <- result$status;  yy <- result$modeling
      if("analysisIdName" %in% colnames(xx)){existNames=TRUE}else{existNames=FALSE}
      if(existNames){
        networkNames <- paste(xx$analysisIdName, as.character(as.POSIXct(as.numeric(xx$analysisId), origin="1970-01-01", tz="GMT")),sep = "_" )
        xx$analysisIdName <- as.character(as.POSIXct(as.numeric(xx$analysisId), origin="1970-01-01", tz="GMT"))
      }
      v <- which(yy$parameter == "analysisId")
      if(length(v) > 0){
        yy <- yy[v,c("analysisId","value")]
        zz <- merge(xx,yy, by="analysisId", all.x = TRUE)
      }else{ zz <- xx; zz$value <- NA}
      if(existNames){
        zz$analysisIdName <- cgiarBase::replaceValues(Source = zz$analysisIdName, Search = "", Replace = "?")
        zz$analysisIdName2 <- cgiarBase::replaceValues(Source = zz$value, Search = zz$analysisId, Replace = zz$analysisIdName)
      }
      if(!is.null(xx)){
        if(existNames){
          colnames(zz) <- cgiarBase::replaceValues(colnames(zz), Search = c("analysisIdName","analysisIdName2"), Replace = c("outputId","inputId") )
        }else{
          colnames(zz) <- cgiarBase::replaceValues(colnames(zz), Search = c("analysisId","value"), Replace = c("outputId","inputId") )
        }
        nLevelsCheck1 <- length(na.omit(unique(zz$outputId)))
        nLevelsCheck2 <- length(na.omit(unique(zz$inputId)))
        if(nLevelsCheck1 > 1 & nLevelsCheck2 > 1){
          X <- with(zz, enhancer::overlay(outputId, inputId))
        }else{
          if(nLevelsCheck1 <= 1){
            X1 <- matrix(ifelse(is.na(zz$inputId),0,1),nrow=length(zz$inputId),1); colnames(X1) <- as.character(na.omit(unique(c(zz$outputId))))
          }else{X1 <- model.matrix(~as.factor(outputId)-1, data=zz); colnames(X1) <- levels(as.factor(zz$outputId))}
          if(nLevelsCheck2 <= 1){
            X2 <- matrix(ifelse(is.na(zz$inputId),0,1),nrow=length(zz$inputId),1); colnames(X2) <- as.character(na.omit(unique(c(zz$inputId))))
          }else{X2 <- model.matrix(~as.factor(inputId)-1, data=zz); colnames(X2) <- levels(as.factor(zz$inputId))}
          mynames <- unique(na.omit(c(zz$outputId,zz$inputId)))
          X <- matrix(0, nrow=nrow(zz), ncol=length(mynames)); colnames(X) <- as.character(mynames)
          if(!is.null(X1)){X[,colnames(X1)] <- X1}
          if(!is.null(X2)){X[,colnames(X2)] <- X2}
        };
        rownames(X) <- networkNames
        colnames(X) <- networkNames
        if(existNames){

        }else{
          rownames(X) <-as.character(as.POSIXct(as.numeric(rownames(X)), origin="1970-01-01", tz="GMT"))
          colnames(X) <-as.character(as.POSIXct(as.numeric(colnames(X)), origin="1970-01-01", tz="GMT"))
        }
        # make the network plot
        n <- network::network(X, directed = FALSE)
        network::set.vertex.attribute(n,"family",zz$module)
        network::set.vertex.attribute(n,"importance",1)
        e <- network::network.edgecount(n)
        network::set.edge.attribute(n, "type", sample(letters[26], e, replace = TRUE))
        network::set.edge.attribute(n, "day", sample(1, e, replace = TRUE))
        library(ggnetwork)
        ggplot2::ggplot(n, ggplot2::aes(x = x, y = y, xend = xend, yend = yend)) +
          ggnetwork::geom_edges(ggplot2::aes(color = family), arrow = ggplot2::arrow(length = ggnetwork::unit(6, "pt"), type = "closed") ) +
          ggnetwork::geom_nodes(ggplot2::aes(color = family), alpha = 0.5, size=5 ) +
          ggnetwork::geom_nodelabel_repel(ggplot2::aes(color = family, label = vertex.names ),
                                          fontface = "bold", box.padding = ggnetwork::unit(1, "lines")) +
          ggnetwork::theme_blank() + ggplot2::ggtitle("Network plot of current analyses available")
      }
    })
    ## render the expected result

    ## render plot of trait distribution
        observeEvent(c(data(),input$version2qSta), { # update trait
          req(data())
          req(input$version2qSta)
          paramsPheno <- data()$metadata$pheno
          paramsPheno <- paramsPheno[which(!duplicated(paramsPheno$value)),]
          paramsPheno <- paramsPheno[which(paramsPheno$parameter != "trait"),]
          traitsSta <- setdiff(paramsPheno$parameter, c("trait","designation"))
          updateSelectInput(session, "feature", choices = traitsSta)
        })
        
        output$plotPredictionsCleanOut <- plotly::renderPlotly({ 
          req(data())
          req(input$version2qSta)
          req(input$trait3Sta)
          result<-data()
          mydata <- result$data$pheno
          ### change column names for mapping
          paramsPheno <- result$metadata$pheno
          paramsPheno <- paramsPheno[which(paramsPheno$parameter != "trait"),]
          colnames(mydata) <- cgiarBase::replaceValues(colnames(mydata), Search = paramsPheno$value, Replace = paramsPheno$parameter )
          mydata <- maskMods(mydata, stampMods(result, input$version2qSta)) # modified values set to NA
          ###
          mappedColumns <- length(which(c("environment","designation","trait") %in% result$metadata$pheno$parameter))
          if(mappedColumns == 3){ # all required columns are present
            mydata$rowindex <- 1:nrow(mydata)
            mydata[, "environment"] <- as.factor(mydata[, "environment"])
            mydata[, "designation"] <- as.factor(mydata[, "designation"])
            #mo <- cleaning[which(cleaning[,"trait"] %in% input$trait3Sta),]
            #mydata$color <- "valid"
            #if(nrow(mo) > 0){mydata$color[which(mydata$rowindex %in% unique(mo$row))]="tagged"}
            mydata$predictedValue <- mydata[,input$trait3Sta]
            mydata <- mydata[,which(!duplicated(colnames(mydata)))]
            p <- ggplot2::ggplot(mydata, ggplot2::aes(x=predictedValue, fill=environment)) +
              ggplot2::geom_histogram(ggplot2::aes(y=ggplot2::after_stat(density)), position="identity", alpha=input$transparency ) +
              ggplot2::theme_classic() + ggplot2::ggtitle("Histogram of trait dispersion by environment") +
              ggplot2::ylab("Density") + ggplot2::xlab("Trait value") + ggplot2::scale_color_brewer(palette="Accent")
            plotly::ggplotly(p)
          }else{}
        })
        # render fieldGrid heatmap
        output$plotFieldGrid <- plotly::renderPlotly({ 
          req(data())
          req(input$version2qSta)
          req(input$trait3Sta)
          ### change column names for mapping (field view uses the field coordinates row/col)
          mydata <- qaMapPheno(data()$data$pheno, data()$metadata$pheno)
          paramsPheno <- data()$metadata$pheno
          mydata <- maskMods(mydata, stampMods(data(), input$version2qSta)) # modified values set to NA
          ###
          mappedColumns <- length(which(c("environment","designation","trait") %in% data()$metadata$pheno$parameter))
          if(mappedColumns == 3){ # all required columns are present

            if(qaHasCoords(paramsPheno)){

              mydata$value <- mydata[, input$trait3Sta]
              maxVal <- max(mydata$value, na.rm = TRUE) # get the maximum value found in the matrix of connectivity
              minVal <- min(mydata$value, na.rm = TRUE) # get the maximum value found in the matrix of connectivity
              meanVal <- mean(mydata$value, na.rm = TRUE) # get the maximum value found in the matrix of connectivity

              if(!is.na(meanVal)){ # there is data
                pf <- ggplot2::ggplot(data = mydata, ggplot2::aes(col, row, fill = value))+
                  ggplot2::geom_tile(color = "white")+
                  ggplot2::scale_fill_gradient2(low = "#E46726", high = "#038542", mid = "gold",
                                                midpoint = meanVal, limit = c(minVal,maxVal), space = "Lab",
                                                name=input$trait3Sta) +
                  ggplot2::theme_minimal()+
                  ggplot2::ylab("") + ggplot2::xlab("") +
                  ggplot2::ggtitle("Field view")  +
                  ggplot2::facet_wrap(~environment, scales = "free") +
                  ggplot2::theme(axis.text.x = ggplot2::element_blank(), axis.text.y = ggplot2::element_blank() )
                plotly::ggplotly(pf)
              }
            }

          }else{}
        })

#plot of correlations

     cor_pval_matrix <- function(df, method = "spearman", conf.level = 0.95) {
      traits <- colnames(df)
      n <- length(traits)

      cor.mat <- matrix(NA, nrow = n, ncol = n, dimnames = list(traits, traits))
      p.mat <- matrix(NA, nrow = n, ncol = n, dimnames = list(traits, traits))

      for (i in seq_len(n)) {
        for (j in seq_len(n)) {
          if (i != j) {
            complete_idx <- complete.cases(df[[i]], df[[j]])
            x <- df[[i]][complete_idx]
            y <- df[[j]][complete_idx]

            if (length(x) >= 3) {
              test <- cor.test(x, y, method = method, conf.level = conf.level)
              cor.mat[i, j] <- test$estimate
              p.mat[i, j] <- test$p.value
            }
          } else{
            cor.mat[i, j] <- 1
            p.mat[i, j] <- 0
          }
        }
      }
      return(list(cor = cor.mat, p = p.mat))
    }
	
    output$plotCorrTrait <- plotly::renderPlotly({
      req(data())
      req(input$traitOutqPhenoMultiple)
      req(input$correlationType)
      # Check if there are more than one selected traits
      req(length(input$traitOutqPhenoMultiple) > 1)
      #mydata <- filtered_data()
      mydata <- data()$data$pheno
      mydata <- maskMods(mydata, stampMods(data(), input$version2qSta)) # modified values set to NA
      
      if(length(input$traitOutqPhenoMultiple) > 1){
        df_num <- mydata[, input$traitOutqPhenoMultiple, drop = FALSE]
        df_num <- df_num[, vapply(df_num, is.numeric, logical(1)), drop = FALSE]
        req(ncol(df_num) > 1)
        p.mat <- cor_pval_matrix(df_num, method = input$correlationType, conf.level = 0.95)
        # Barring the no significant coefficient
        g<-ggcorrplot::ggcorrplot(p.mat$cor, hc.order = TRUE, type = "lower", p.mat = p.mat$p, lab=T,
                                  colors = c("#E46726", "white", "#038542"), show.diag = T)
        plotly::ggplotly(g)
      } else {
        print("Select more than one!")
      }
    }
    )

    # fixed effect covariates
    observeEvent(c(data(),input$version2qSta,input$genoUnitOutqP, input$traitOutqPhenoMultiple), {
      req(data())
      req(input$version2qSta)
      req(input$genoUnitOutqP)
      req(input$traitOutqPhenoMultiple)
      dtSta <- data()
      traitsSta <- unique(dtSta$metadata$pheno$value[dtSta$metadata$pheno$parameter == "trait"])
      '%!in%' <- function(x,y)!('%in%'(x,y))
      updateSelectInput(session, "fixedTermqaSta2", choices = traitsSta[traitsSta%!in%input$traitOutqPhenoMultiple])
    })
    # reactive table for trait family distributions
    dtDistTrait = reactive({
      req(data())
      req(input$traitOutqPhenoMultiple)
      dtSta <- data()
      dtSta <- dtSta$data$pheno
      traitNames = input$traitOutqPhenoMultiple
      mm = matrix(0,nrow = 8, ncol = length(traitNames));
      rownames(mm) <- c(
        "gaussian(link = 'identity')",
        "quasi(link = 'identity', variance = 'constant')",
        "binomial(link = 'logit')",
        "Gamma(link = 'inverse')",
        "inverse.gaussian(link = '1/mu^2')",
        "poisson(link = 'log')",
        "quasibinomial(link = 'logit')",
        "quasipoisson(link = 'log')"
      );
      colnames(mm) <- traitNames
      dtProvTable = as.data.frame(mm);  colnames(dtProvTable) <- traitNames
      return(dtProvTable)
    })
    xx = reactiveValues(df = NULL)
    observe({
      df <- dtDistTrait()
      xx$df <- df
    })
    output$traitDistqaSta = DT::renderDT(xx$df,
                                       selection = 'none',
                                       editable = TRUE,
                                       server = FALSE,
                                       options = list( #paging=FALSE,
                                         # searching=FALSE,
                                         scrollX = TRUE
                                         # initComplete = I("function(settings, json) {alert('Done.');}")
                                       )
    )
    
    ##
    observeEvent(input$traitDistqaSta_cell_edit, {
      info = input$traitDistqaSta_cell_edit
      utils::str(info)
      i = info$row
      j = info$col
      v = info$value
      xx$df[i, j] <- isolate(DT::coerceValue(v, xx$df[i, j]))
    })  
    
    ## render summaries
    output$summariesSta <-  DT::renderDT({
      req(data())
      req(input$version2qSta)
      req(input$feature)
      dtSta <- data() # dtSta<- result
      ### change column names for mapping
      paramsPheno <- data()$metadata$pheno
      paramsPheno <- paramsPheno[paramsPheno$parameter != "trait",]
      paramsPheno <- paramsPheno[which(!duplicated(paramsPheno$value)),]
      colnames(dtSta$data$pheno) <- cgiarBase::replaceValues(colnames(dtSta$data$pheno), Search = paramsPheno$value, Replace = paramsPheno$parameter )
      ### avoid columns mother and father in the pehnotype file
      '%!in%' <- function(x,y)!('%in%'(x,y))
      
      null.pedigree <- as.logical(max(!is.na(c(dtSta$data$pedigree$mother, dtSta$data$pedigree$father))))
      
      if(null.pedigree){
        paramsPed <- data()$metadata$pedigree
        colnames(dtSta$data$pedigree) <- cgiarBase::replaceValues(colnames(dtSta$data$pedigree), Search = paramsPed$value, Replace = paramsPed$parameter )
        myped <- unique(dtSta$data$pedigree[,c("designation","mother","father")])
        mydata <- usablePheno(dtSta$data$pheno, dtSta)
        #mydata <- merge(dtSta$data$pheno, myped, by="designation", all.x = TRUE)
        mydata <- merge(mydata, myped, by="designation", all.x = TRUE)
      }else{
        mydata <- usablePheno(dtSta$data$pheno, dtSta)
      }
      if(nrow(mydata) == 0 || !(input$feature %in% colnames(mydata)) || all(is.na(mydata[[input$feature]]))){
        return(DT::datatable(data.frame(Message = paste0("No data available to summarize by '", input$feature, "' with the selected stamp and traits.")),
                             rownames = FALSE, options = list(dom = "t")))
      }
      
      if(null.pedigree){
        m1 <- aggregate(as.formula(paste("designation~" ,input$feature)), FUN=function(x){length(unique(x))}, data=mydata)
        m2 <- aggregate(as.formula(paste("mother~" ,input$feature)), FUN=function(x){length(unique(x))}, data=mydata)
        m3 <- aggregate(as.formula(paste("father~" ,input$feature)), FUN=function(x){length(unique(x))}, data=mydata)
        resTable <- cbind(m1,m2[,2,drop=FALSE],m3[,2,drop=FALSE])
      }else{
        resTable <- aggregate(as.formula(paste("designation~" ,input$feature)), FUN=function(x){length(unique(x))}, data=mydata)
      }
      
      
      DT::datatable(resTable, extensions = 'Buttons',
                    options = list(dom = 'Blfrtip',scrollX = TRUE,buttons = c('copy', 'csv', 'excel', 'pdf', 'print'),
                                   lengthMenu = list(c(10,20,50,-1), c(10,20,50,'All'))),
                    caption = htmltools::tags$caption(
                      style = 'color:cadetblue', #caption-side: bottom; text-align: center;
                      htmltools::em('Summary of number of individuals, mothers and fathers available in the dataset.')
                    )
      )
      
    }, server = FALSE)
    
    ## render designs
    output$dtFieldTraC <-  DT::renderDT({
      req(data())
      req(input$version2qSta)
      object <- data()
      dtProv <- usablePheno(object$data$pheno, object) # plots that still have data
      paramsPheno <- object$metadata$pheno
      if(!is.null(paramsPheno)){
        paramsPheno <- paramsPheno[which(paramsPheno$parameter != "trait"),]
        dtProv <- qaMapPheno(dtProv, object$metadata$pheno)
        dtProvNames <- c("rowDes","colDes","rep","iBlock")
        envCol <- paramsPheno[which(paramsPheno$parameter == "environment"),"value"]
        if(length(envCol) > 0){
          fieldNames <- as.character(unique(dtProv[,"environment"]))
          spD <- split(dtProv,dtProv[,"environment"])
          presentFactors <- paramsPheno$parameter[which(paramsPheno$parameter %in% dtProvNames)]
          presentFactorsPerField <- lapply(spD, function(x){
            apply(x[,presentFactors, drop=FALSE], 2, function(y){length(unique(y))})
          })
          presentFactorsPerField <- do.call(rbind, presentFactorsPerField)
          dtProvTable = as.data.frame(presentFactorsPerField)  
          #print(rownames(dtProvTable))
          #print(fieldNames)
          #rownames(dtProvTable) <- fieldNames
          DT::datatable(dtProvTable, extensions = 'Buttons',
                        options = list(dom = 'Blfrtip',scrollX = TRUE,buttons = c('copy', 'csv', 'excel', 'pdf', 'print'),
                                       lengthMenu = list(c(10,20,50,-1), c(10,20,50,'All'))),
                        caption = htmltools::tags$caption(
                          style = 'color:cadetblue', #caption-side: bottom; text-align: center;
                          htmltools::em('Experimental design factors present per environment.')
                        )
          )
        }
      }
    }, server = FALSE)
    
    
    
#Start calculate residuals
## reactiveValues GLOBAL del server
rv <- reactiveValues(allRes = NULL, inputs = NULL, skipped = NULL)

# residuals computed for other inputs are not valid anymore
observeEvent(list(input$version2qSta, input$traitOutqPhenoMultiple, input$genoUnitOutqP, input$outMethodQaMb, input$fixedTermqaSta2, input$covPvalueQaMb), {
  cur <- list(input$version2qSta, sort(input$traitOutqPhenoMultiple), sort(input$genoUnitOutqP), input$outMethodQaMb, sort(input$fixedTermqaSta2), input$covPvalueQaMb)
  if(!is.null(rv$allRes) && !identical(rv$inputs, cur)){
    rv$allRes <- NULL
    output$outStaRes2 <- renderUI(NULL)
  }
}, ignoreNULL = FALSE, ignoreInit = TRUE)

#----------------------------------------------------------
# BOTON
#----------------------------------------------------------
observeEvent(input$runONE, {

  req(data())
  req(input$version2qSta)
  req(input$traitOutqPhenoMultiple)
  req(input$genoUnitOutqP)

  shinybusy::show_modal_spinner('fading-circle',text = 'Processing...')
	dtSta <- data()
	#source("C:/Users/RAPACHECO/OneDrive - CIMMYT/Documents/CIMMYT/2026/Bioflow/resMod.R")
	#source("C:/Users/RAPACHECO/OneDrive - CIMMYT/Documents/CIMMYT/2026/Bioflow/pplotmod.R")
	res <- try(
		cgiarPipeline::resMod(
	  #resMod(
		phenoDTfile = dtSta,
		analysisId = input$version2qSta,
		trait = input$traitOutqPhenoMultiple,
		genoUnit = input$genoUnitOutqP,
		addRes=FALSE,
		iterations = 2,
		method = input$outMethodQaMb,
		covariates = input$fixedTermqaSta2,
		covPvalue = if(is.null(input$covPvalueQaMb) || is.na(input$covPvalueQaMb)) 0.05 else input$covPvalueQaMb,
		verbose = TRUE
		),
		silent = TRUE
	)
  shinybusy::remove_modal_spinner()
  # trait x occurrence combinations that could not be analysed (reason per combination)
  rv$skipped <- if(!inherits(res, "try-error")) attr(res, "skipped") else NULL
 
  if(!inherits(res, "try-error") && is.data.frame(res) && nrow(res) > 0) {
    updateTabsetPanel(session,"tabInput",selected = "ResAna")
    updateSelectInput(session, "traitOutqPheno2", choices = unique(res$trait), selected = unique(res$trait)[1])
    updateSelectInput(session, "EnvOutqPheno2", choices = unique(res$environment), selected = unique(res$environment)[1])
	#updateNumericInput(session, "thrCook", value=unique(res$thr)[1])
    rv$allRes <- res
    rv$allRes$idRow <- seq_len(nrow(rv$allRes))
    rv$inputs <- list(input$version2qSta, sort(input$traitOutqPhenoMultiple), sort(input$genoUnitOutqP), input$outMethodQaMb, sort(input$fixedTermqaSta2), input$covPvalueQaMb)
	output$outStaRes2 <- renderUI({  tags$div(  style = " font-size:18px; font-weight:bold; color:white; padding:10px;",
		'Ready!!, please go to the next tab "Residual analysis"')})
  } else {
    msg <- if(inherits(res, "try-error")) conditionMessage(attr(res, "condition")) else {
      sk <- rv$skipped
      if(is.data.frame(sk) && nrow(sk) > 0) paste0("No trait x occurrence combination could be analysed. Reasons: ",
                                                   paste(unique(sk$reason), collapse = "; "), ".") else
        "No trait x occurrence combination could be fitted (check that the traits are numeric and have variance)."
    }
    output$outStaRes2 <- renderUI({  tags$div(  style = " font-size:16px; font-weight:bold; color:#ffcdd2; padding:10px;",
	    "Residual calculation failed: ", msg)})
  }

})
#----------------------------------------------------------
#  EXAMPLES
#----------------------------------------------------------
output$diagnostic_image <- renderUI({

  file <- switch(
    input$diagnostic_example,
    "Nonlinearity"      = "www/caso1.png",
    "Heteroscedasticity"= "www/caso2.png",
    "Outliers"          = "www/caso3.png",
	  "High CookD"        = "www/caso4.png",
    "High Leverage"     = "www/caso5.png",
    "NonNormality"      = "www/caso6.png",
	  "Groups"            = "www/caso7.png"
  )

  img(src = file, width = "100%")
})

#----------------------------------------------------------
# TABLA
#----------------------------------------------------------
# subset shown in the table (same order used by the edit handler)
resView <- function(){
  tmpRes <- rv$allRes[
    rv$allRes$trait == input$traitOutqPheno2 &
    rv$allRes$environment == input$EnvOutqPheno2, , drop = FALSE
  ]
  tmpRes[order(tmpRes$outlier != "outlier", tmpRes$idRow), , drop = FALSE]
}
# columns shown in the table (the model formula is shown above the table instead)
resViewTable <- function(){
  tmpRes <- resView()
  tmpRes <- tmpRes[, setdiff(colnames(tmpRes), c("model", "rowCoord", "colCoord")), drop = FALSE]
  names(tmpRes)[names(tmpRes) == "outlier"] <- "outlier (editable)"
  tmpRes
}
output$resModelInfo <- renderUI({
  req(rv$allRes, input$traitOutqPheno2, input$EnvOutqPheno2)
  m <- unique(resView()$model)
  if(length(m) == 0 || all(is.na(m))) return(NULL)
  div(style = "margin:6px 0; padding:8px 12px; border-left:5px solid #008b8b; background:#f4f9f9; color:#000;",
      icon("square-root-variable"), " ", strong("Model used: "), code(paste(m, collapse = " ; ")))
})

output$ResOut <- DT::renderDT({

  req(rv$allRes)
  req(input$traitOutqPheno2)
  req(input$EnvOutqPheno2) 

  tmpRes <- resViewTable()
  editCol <- which(names(tmpRes) == "outlier (editable)") # JS index (0 = row names)
  numeric_output <- intersect(c("Observed","fitted","residuals","cookD","leverage","stdt","N","p","madrResid","pHolm"), colnames(tmpRes))
  DT::formatRound( DT::datatable(tmpRes, editable = list(target = "cell", disable = list(columns = setdiff(0:ncol(tmpRes), editCol))),
      options = list(dom = 'Blfrtip',scrollX = TRUE, buttons = c('copy','csv','excel','pdf'),
        lengthMenu = list(c(10,20,50,-1), c(10,20,50,'All')),
		columnDefs = list(list(targets = editCol,createdCell = htmlwidgets::JS("function(td, cellData, rowData, row, col) {$(td).attr('title','Editable column: double click to modify');}")))    
		)),numeric_output)|>  
  DT::formatStyle('outlier (editable)',backgroundColor = DT::styleEqual( c("GOOD","outlier"), c("#A4D65E","#FF7F7F")))|>
  DT::formatStyle('outlierFinal',backgroundColor = DT::styleEqual( c("GOOD","outlier"), c("#A4D65E","#FF7F7F")))
  
})

#----------------------------------------------------------
# EDICION DE TABLA
#----------------------------------------------------------
observeEvent(input$ResOut_cell_edit, {

  req(rv$allRes)
  info <- input$ResOut_cell_edit

  i <- info$row
  v <- info$value

  tmpRes <- resView()
  # only the 'outlier (editable)' column can change a decision
  if(!identical(as.integer(info$col), which(names(resViewTable()) == "outlier (editable)"))) return()

  real_id <- tmpRes$idRow[i]

  real_row <- which(rv$allRes$idRow == real_id)

  v <- trimws(v)
  if(tolower(v) %in% c("good", "outlier")) {
    rv$allRes[real_row, "outlierFinal"] <- ifelse(tolower(v) == "good", "GOOD", "outlier")
  } else {
    showNotification("Please type GOOD or outlier.", type = "warning")
  }

})

#----------------------------------------------------------
# GRAFICO
#----------------------------------------------------------
output$plotResidual <- plotly::renderPlotly({

  req(rv$allRes)
  req(input$traitOutqPheno2)
  req(input$EnvOutqPheno2)

  tmpResP <- rv$allRes[
    rv$allRes$trait == input$traitOutqPheno2 &
    rv$allRes$environment == input$EnvOutqPheno2,
  ]
  tmpResP$outlier<-tmpResP$outlierFinal
  cgiarPipeline::pplotmod(df = tmpResP)
  #pplotmod(df = tmpResP)  
})

#----------------------------------------------------------
# VARIOGRAM of the residuals (row x col)
#----------------------------------------------------------
output$plotVariogram <- plotly::renderPlotly({
  req(rv$allRes, input$traitOutqPheno2, input$EnvOutqPheno2)
  d <- resView()
  if(!all(c("rowCoord", "colCoord") %in% colnames(d))){
    return(plotly::plot_ly() %>% plotly::add_annotations(text = "Update cgiarPipeline (resMod) to obtain the field coordinates needed for the variogram.",
                                                         x = 0.5, y = 0.5, showarrow = FALSE))
  }
  d <- d[d$outlierFinal != "outlier", , drop = FALSE]
  plotVariogramRC(variogramRC(d$rowCoord, d$colCoord, d$residuals),
                  title = paste0("Sample variogram - ", input$traitOutqPheno2, " / ", input$EnvOutqPheno2))
})

#----------------------------------------------------------
# status + summary of flagged outliers (all traits/environments)
#----------------------------------------------------------
output$resStatus <- renderUI({
  if(is.null(rv$allRes)){
    return(div(class = "alert alert-info", icon("circle-info"), " ",
               "No residuals yet. Go to 'Pick effect(s)' and click 'Calculate Residuals'.",
               " If you change the stamp, traits or genetic unit, residuals must be calculated again."))
  }
  nOut <- sum(rv$allRes$outlierFinal == "outlier", na.rm = TRUE)
  sk <- rv$skipped
  tagList(
    div(class = "alert alert-success", icon("check"), " ",
        strong(paste(nOut, "observations will be tagged as outliers")),
        paste0(" (out of ", nrow(rv$allRes), " analysed) using the rule ",
               if(identical(attr(rv$allRes, "method"), "bhmadr") || identical(rv$inputs[[4]], "bhmadr")) "BH-MADR" else "2 of 3 criteria",
               ". Review them below and then go to 'Run analysis'.")),
    if(is.data.frame(sk) && nrow(sk) > 0){
      div(class = "alert alert-warning", icon("triangle-exclamation"), " ",
          strong(paste(nrow(sk), "trait x occurrence combination(s) could not be checked for outliers:")),
          tags$ul(lapply(seq_len(min(nrow(sk), 15)), function(k) tags$li(paste0(sk$trait[k], " - ", sk$environment[k], ": ", sk$reason[k])))),
          if(nrow(sk) > 15) paste("...and", nrow(sk) - 15, "more."))
    }
  )
})
resSummaryTab <- reactive({
  req(rv$allRes)
  d <- rv$allRes
  req(nrow(d) > 0)
  dd <- data.frame(trait = d$trait, environment = d$environment, observations = 1L,
                   flagged = as.integer(d$outlier == "outlier"), final = as.integer(d$outlierFinal == "outlier"))
  agg <- aggregate(cbind(observations, flagged, final) ~ trait + environment, data = dd, FUN = sum)
  agg$pct <- round(100 * agg$final / agg$observations, 1)
  if(all(c("pass", "model") %in% colnames(d))){
    dd2 <- data.frame(trait = d$trait, environment = d$environment, pass2 = as.integer(d$outlier == "outlier" & d$pass > 1))
    p2 <- aggregate(pass2 ~ trait + environment, data = dd2, FUN = sum)
    md <- d[!duplicated(d[, c("trait", "environment")]), c("trait", "environment", "model")]
    agg <- merge(merge(agg, p2, by = c("trait", "environment"), all.x = TRUE), md, by = c("trait", "environment"), all.x = TRUE)
  }else{ agg$pass2 <- NA; agg$model <- NA }
  if(all(c("flagCriteria", "flagBHMADR") %in% colnames(d))){
    dd3 <- data.frame(trait = d$trait, environment = d$environment,
                      byCriteria = as.integer(d$flagCriteria %in% TRUE), byBHMADR = as.integer(d$flagBHMADR %in% TRUE))
    agg <- merge(agg, aggregate(cbind(byCriteria, byBHMADR) ~ trait + environment, data = dd3, FUN = sum),
                 by = c("trait", "environment"), all.x = TRUE)
  }else{ agg$byCriteria <- NA; agg$byBHMADR <- NA }
  agg <- agg[, c("trait", "environment", "observations", "flagged", "final", "pct", "pass2", "byCriteria", "byBHMADR", "model")]
  agg[order(-agg$pct, agg$trait, agg$environment), , drop = FALSE]
})
output$resSummary <- DT::renderDT({
  agg <- resSummaryTab()
  colnames(agg) <- c("trait", "environment", "observations", "flagged by model", "final outliers", "% final", "found in 2nd pass",
                     "rule: 2 of 3", "rule: BH-MADR", "model used")
  DT::formatStyle(DT::datatable(agg, rownames = FALSE, selection = "single",
                                caption = "Outliers by trait x environment (click a row to inspect it below)",
                                options = list(pageLength = 5, dom = "tip", scrollX = TRUE)),
                  "% final", backgroundColor = DT::styleInterval(c(5, 15 - 1e-9), c("#ffffff", "#ffcc80", "#ef9a9a")))
})
# clicking a summary row selects that trait / environment in the detail view
observeEvent(input$resSummary_rows_selected, {
  agg <- resSummaryTab()
  k <- input$resSummary_rows_selected
  if(length(k) == 1 && k <= nrow(agg)){
    updateSelectInput(session, "traitOutqPheno2", selected = agg$trait[k])
    updateSelectInput(session, "EnvOutqPheno2", selected = agg$environment[k])
  }
})

#----------------------------------------------------------
# warning
#----------------------------------------------------------
output$warnRes <- renderUI({

  req(rv$allRes)
  req(input$traitOutqPheno2)
  req(input$EnvOutqPheno2)

  tmpResP <- rv$allRes[
    rv$allRes$trait == input$traitOutqPheno2 &
    rv$allRes$environment == input$EnvOutqPheno2,
  ]

  if(length(which(tmpResP$outlier == "outlier")) >= (nrow(tmpResP) * 0.15)) {  

    div(
      style = "
        color:#856404;
        background-color:#fff3cd;
        border:1px solid #ffeeba;
        padding:15px;
        border-radius:5px;
        font-weight:500;
      ",

      strong("Warning: "),
      
      "A large proportion of observations have been flagged as outliers, ",
      "indicating non-normal residuals. Apply a variance-stabilising ",
      "transformation (log, square-root, Box-Cox) and refit. ",
      "If the issue persists, consider excluding this trait ",
      "or environment from the analysis."

    )

  }

})

    output$runSummaryQaMb <- renderUI({
      box <- function(col, ...) div(style = paste0("padding:10px 14px; border-left:5px solid ", col, "; background:#f7f7f7;"), ...)
      if(is.null(rv$allRes)){
        return(box("#ef6c00", icon("triangle-exclamation"), " ", strong("Residuals have not been calculated."),
                   " Go to 'Pick effect(s)' and click 'Calculate Residuals' first."))
      }
      nOut <- sum(rv$allRes$outlierFinal == "outlier", na.rm = TRUE)
      box("#008b8b", icon("circle-info"), " ",
          strong(paste(nOut, "outlier(s) will be tagged")),
          " for ", paste(unique(rv$allRes$trait), collapse = ", "), ". ",
          "Then a Single Occurrence Analysis (SOA, BLUEs/BLUPs) is run without them; its stamp can be used directly in the Multi Occurrence Analysis.")
    })

    reportResult <- reactiveVal(NULL) # object used by the downloadable dashboard

    outQaMb <- eventReactive(input$runQaMb, {      
        req(data())
        if(is.null(rv$allRes)){
          cat("Please calculate the residuals first ('Pick effect(s)' > 'Calculate Residuals').")
          return(invisible())
        }
        
		shinybusy::show_modal_spinner('fading-circle', text = 'Processing...')
		on.exit(shinybusy::remove_modal_spinner(), add = TRUE)
        ## get the outlier table
        tmpOut<-rv$allRes[which(rv$allRes$outlierFinal=="outlier"),]
        ## get data structure and the analysis id (always defined, even if there
        ## are no tagged outliers, so the resMod / staLMM calls below never fail)
        result <- data()
        analysisId <- as.numeric(Sys.time())
		# NOTE: tables are built with data.frame() (not cbind()) so analysisId, row and
		# value stay numeric and match the numeric analysisId stored in status.
		if(nrow(tmpOut) > 0){
		  modificar <- data.frame(module = "qaMb", analysisId = analysisId, trait = as.character(tmpOut$trait),
		                          reason = "outlierRes", row = as.numeric(tmpOut$idRowR), value = as.numeric(tmpOut$Observed),
		                          stringsAsFactors = FALSE)
		  if(!is.null(result$modifications$pheno)){ modificar <- modificar[, intersect(colnames(result$modifications$pheno), colnames(modificar)), drop = FALSE] }
		  result$modifications$pheno <- rbind(result$modifications$pheno, modificar)
		}
		# thresholds used per trait x environment
		df_unique <- rv$allRes[!duplicated(rv$allRes[, c("trait","environment")]), , drop = FALSE]
		newParamsPheno <- rbind(
		  data.frame(module = "qaMb", analysisId = analysisId, trait = as.character(df_unique$trait), environment = as.character(df_unique$environment),
		             parameter = "cookD", value = as.character(round(4 / df_unique$N, 4)), stringsAsFactors = FALSE),
		  data.frame(module = "qaMb", analysisId = analysisId, trait = as.character(df_unique$trait), environment = as.character(df_unique$environment),
		             parameter = "leverage", value = as.character(round((2 * df_unique$p) / df_unique$N, 4)), stringsAsFactors = FALSE),
		  data.frame(module = "qaMb", analysisId = analysisId, trait = as.character(df_unique$trait), environment = as.character(df_unique$environment),
		             parameter = "outlierRule", value = if(is.null(input$outMethodQaMb)) "criteria" else input$outMethodQaMb, stringsAsFactors = FALSE)
		)
		if(!is.null(result$modeling)){ newParamsPheno <- newParamsPheno[, intersect(colnames(result$modeling), colnames(newParamsPheno)), drop = FALSE] }
		result$modeling <- rbind(result$modeling, newParamsPheno)
		# the qaMb stamp is ALWAYS registered (also with 0 outliers): staLMM/resMod use the
		# latest qaMb stamp, so skipping it would silently apply outliers from an older run.
		newStatus <- data.frame(module="qaMb", analysisId=analysisId, analysisIdName=input$analysisIdName)
		if(!is.null(result$status)){ newStatus <- newStatus[, colnames(result$status), drop = FALSE] }
		result$status <- rbind(result$status, newStatus)
		data(result)
    myFamily = apply(xx$df,2,function(y){rownames(xx$df)[which(y > 0)[1]]})
    dontHaveDist <- which(is.na(myFamily))
    if(length(dontHaveDist) > 0){myFamily[dontHaveDist] <- "gaussian(link = 'identity')"}
    
        
		res2 <- try(
		  cgiarPipeline::resMod(
		  #resMod(
			  phenoDTfile = result,
			  analysisId = input$version2qSta,
			  trait = input$traitOutqPhenoMultiple,
			  genoUnit = input$genoUnitOutqP,	
			  addRes=TRUE,
			  iterations = 1, # diagnostics after removing the tagged outliers (no new tagging)
			  method = if(is.null(input$outMethodQaMb)) "criteria" else input$outMethodQaMb,
			  covariates = input$fixedTermqaSta2,
			  covPvalue = if(is.null(input$covPvalueQaMb) || is.na(input$covPvalueQaMb)) 0.05 else input$covPvalueQaMb,
			  verbose = TRUE
		),
		silent = TRUE
		)
		
		# residual diagnostics after removing the outliers (read by the dashboard).
		# Column layout kept as before; numeric columns stay numeric so the
		# predictions table does not turn predictedValue/stdError into text.
		if(!inherits(res2, "try-error") && is.data.frame(res2) && nrow(res2) > 0){
		  predRes <- data.frame(module = "qaMb", analysisId = analysisId,
		                        pipeline = as.character(res2$idRowR), trait = as.character(res2$trait),
		                        gid = paste0(res2$N, "_", res2$p), designation = as.character(res2$designation),
		                        mother = as.character(res2$repF), father = as.character(res2$stdt),
		                        entryType = as.character(res2$outlierFinal), environment = as.character(res2$environment),
		                        predictedValue = as.numeric(res2$fitted), stdError = as.numeric(res2$residuals),
		                        reliability = as.numeric(res2$cookD), effectType = as.character(res2$leverage),
		                        stringsAsFactors = FALSE)
		  if(!is.null(result$predictions)){
		    for(cc in setdiff(colnames(result$predictions), colnames(predRes))) predRes[[cc]] <- NA
		    predRes <- predRes[, colnames(result$predictions), drop = FALSE]
		  }
		  result$predictions <- rbind(result$predictions, predRes)
		  data(result)
		}
		
		resSta <- try(cgiarPipeline::staLMM(phenoDTfile = result, analysisId=input$version2qSta,
		                                    trait=input$traitOutqPhenoMultiple,
		                                    traitFamily = myFamily,
		                                    fixedTerm = input$fixedTermqaSta2,
		                                    covPvalue = if(is.null(input$covPvalueQaMb) || is.na(input$covPvalueQaMb)) 0.05 else input$covPvalueQaMb,
		                                    returnFixedGeno=input$genoAsFixedSta, 
		                                    genoUnit = input$genoUnitOutqP,
		                                    verbose = input$verboseSta, 
		                                    maxit = input$maxitSta),
		              silent=TRUE
		)
		
		if(!inherits(resSta,"try-error")) {
		  if("analysisIdName" %in% colnames(resSta$status)){resSta$status$analysisIdName[nrow(resSta$status)] <- paste(input$analysisIdName,"_SOA")}
		  data(resSta) # update data with results
		  result <- resSta # the report also shows the SOA covariate tests
		  # persist to tempdir() so the Output-tab report can load the STA results
		  #try({ save(resSta, file = file.path(tempdir(), "resultSta.RData")) }, silent = TRUE)
		  cat(paste("Single Occurrence Analysis step with id:",as.POSIXct(resSta$status$analysisId[length(resSta$status$analysisId)], origin="1970-01-01", tz="GMT"),"saved. Please proceed to perform your Multi Occurrence Analysis using this time stamp."))
		  output$outSta2 <- renderPrint({
		    cat(paste("Single Occurrence Analysis step with id:",as.POSIXct(resSta$status$analysisId[length(resSta$status$analysisId)], origin="1970-01-01", tz="GMT"),"saved. Please proceed to perform your Multi Occurrence Analysis using this time stamp."))
		  })
		  updateTabsetPanel(session, "tabsMain", selected = "outputTabs")
		}else{
		  cat(paste("Analysis failed with the following error message: \n\n",resSta[[1]]))
		  output$outSta2 <- renderPrint({
		    cat(paste("Analysis failed with the following error message: \n\n",resSta[[1]]))
		  })
		}
    
        # persist to tempdir() (always writable / stable in the session) so the
        # report shown in the Output tab can load the qaMb results.
        #try({ save(result, file = file.path(tempdir(), "resultQaPheno.RData")) }, silent = TRUE)
        cat(paste("Modifications to phenotype information saved with id:",as.POSIXct( analysisId, origin="1970-01-01", tz="GMT")))
        updateTabsetPanel(session, "tabsMain", selected = "outputTabs")
        reportResult(result)

        if(!inherits(result,"try-error")) { # if all goes well in the run
          # ## Report tab		  
          output$reportQaPheno <- renderUI({
            HTML(markdown::markdownToHTML(knitr::knit(system.file("rmd","reportQaPheno.Rmd",package="bioflow"), quiet = TRUE), fragment.only=TRUE))
          })

          output$downloadReportQaPheno <- downloadHandler(
            filename = function() {
              paste(paste0('qaSOA_dashboard_',gsub("-", "", Sys.Date())), sep = '.', switch(
                "HTML", PDF = 'pdf', HTML = 'html', Word = 'docx'
              ))
            },
            content = function(file) {
              src <- normalizePath(system.file("rmd","reportQaPheno.Rmd",package="bioflow"))
              # temporarily switch to the temp dir, in case you do not have write
              # permission to the current working directory. The data object was
              # already saved to tempdir() by the run step, and the report looks it
              # up there, so no extra copy of the .RData is needed.
              owd <- setwd(tempdir())
              on.exit(setwd(owd))
              file.copy(src, 'report.Rmd', overwrite = TRUE)
              shinybusy::show_modal_spinner('fading-circle', text = 'Processing...')
              repEnv <- new.env(parent = globalenv())
              assign("result", reportResult(), envir = repEnv)
              out <- rmarkdown::render('report.Rmd', params = list(toDownload=TRUE),switch(
                "HTML",
                HTML = rmdformats::robobook(toc_depth = 4)
                # HTML = rmarkdown::html_document()
              ), envir = repEnv)
              shinybusy::remove_modal_spinner()
              file.rename(out, file)
            }
          )

          output$outQaMb2 <- renderPrint({
            cat(paste("Modifications to phenotype information saved with id:",as.POSIXct( analysisId, origin="1970-01-01", tz="GMT")))
          })

        }else{ hideAll$clearAll <- TRUE}

        hideAll$clearAll <- FALSE
      
    })

    output$outQaMb <- renderPrint({
      outQaMb()
    })

  })
}

## To be copied in the UI
# mod_qaStaApp_ui("qaStaApp_1")

## To be copied in the server
# mod_qaStaApp_server("qaStaApp_1")
