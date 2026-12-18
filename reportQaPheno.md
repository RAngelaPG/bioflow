---
title: "Model-Based Outlier Detection Report"
author: "Contact:<a href = 'https://github.com/Breeding-Analytics/bioflow' target = '_blank'>Breeding Analytics Team, OneCGIAR</a> breedinganalytics@cgiar.org"
date: "December 18, 2026"  
output: html_document
params:
  toDownload: TRUE
---




<div style = "width:auto; height:auto; overflow:auto">


</div>



### Table of modifications

The following table shows the modifications that have been saved in your analysis object and that will be applied to the raw phenotypic data when this specific time stamp (ID) is selected/used in other analytical modules (e.g., single occurrence analysis module).

<!--html_preserve--><div class="shiny-input-panel">
<div class="shiny-flow-layout">
<div>
<div class="form-group shiny-input-container">
<label class="control-label" id="qaStaApp_1-traitQa-label" for="qaStaApp_1-traitQa">Trait to visualize:</label>
<div>
<select id="qaStaApp_1-traitQa" class="shiny-input-select"><option value="GY_MOI15_5_CMP_THA" selected>GY_MOI15_5_CMP_THA</option></select>
<script type="application/json" data-for="qaStaApp_1-traitQa" data-nonempty="">{"plugins":["selectize-plugin-a11y"]}</script>
</div>
</div>
</div>
</div>
</div><!--/html_preserve-->

<!--html_preserve--><div class="datatables html-widget html-widget-output shiny-report-size html-fill-item" id="qaStaApp_1-out96277c478058d9be" style="width:100%;height:auto;"></div><!--/html_preserve-->

<p>&nbsp;</p>

### Diagnostic plot after modifications
After remove the outlier in te step before, you can see in the plots the final behavior of the residual test.

<!--html_preserve--><div class="shiny-input-panel">
<div class="shiny-flow-layout">
<div>
<div class="form-group shiny-input-container">
<label class="control-label" id="qaStaApp_1-traitQaResP-label" for="qaStaApp_1-traitQaResP">Trait to visualize:</label>
<div>
<select id="qaStaApp_1-traitQaResP" class="shiny-input-select"><option value="GY_MOI15_5_CMP_THA" selected>GY_MOI15_5_CMP_THA</option></select>
<script type="application/json" data-for="qaStaApp_1-traitQaResP" data-nonempty="">{"plugins":["selectize-plugin-a11y"]}</script>
</div>
</div>
</div>
<div>
<div class="col-sm-12"></div>
</div>
<div>
<div class="form-group shiny-input-container">
<label class="control-label" id="qaStaApp_1-envQaResP-label" for="qaStaApp_1-envQaResP">Environment to visualize:</label>
<div>
<select id="qaStaApp_1-envQaResP" class="shiny-input-select"><option value="envAguaFriaPuebla2023" selected>envAguaFriaPuebla2023</option>
<option value="envAguaFriaPuebla2025">envAguaFriaPuebla2025</option>
<option value="envCualiacanSinaloaFundacionProduceSinaloaAC">envCualiacanSinaloaFundacionProduceSinaloaAC</option>
<option value="envLosMochisAhomeSinaloa">envLosMochisAhomeSinaloa</option>
<option value="envPuertoVallartaJalisco">envPuertoVallartaJalisco</option>
<option value="envSanJuandeAbajoNayarit">envSanJuandeAbajoNayarit</option></select>
<script type="application/json" data-for="qaStaApp_1-envQaResP" data-nonempty="">{"plugins":["selectize-plugin-a11y"]}</script>
</div>
</div>
</div>
</div>
</div><!--/html_preserve-->

<div style = "width:auto; height:900px; overflow:auto">

<!--html_preserve--><div class="plotly html-widget html-widget-output shiny-report-size shiny-report-theme html-fill-item" id="qaStaApp_1-out8483671d2456de34" style="width:100%;height:400px;"></div><!--/html_preserve-->
</div>

<p>&nbsp;</p>

### Variogram of the final residuals

Sample variogram of the residuals of the final model (after removing the tagged outliers) over the field coordinates (row/col). The residuals are the ones used for the outlier tests, i.e. after removing the design effects and, when the AR1(row) x AR1(col) residual was fitted, the part of each residual predicted by its neighbours. A flat surface means that no spatial pattern is left; a surface that keeps increasing with the distance indicates a field trend that the model did not capture.

<!--html_preserve--><div class="plotly html-widget html-widget-output shiny-report-size shiny-report-theme html-fill-item" id="qaStaApp_1-outebc5ca50d30c0ed2" style="width:100%;height:400px;"></div><!--/html_preserve-->

<p>&nbsp;</p>

### Covariates in the single occurrence analysis

Each covariate is tested in every occurrence with a Wald test in the genotype-fixed model and kept only when its p-value is below the threshold. Covariates should not be affected by the genotype (e.g. stand count); correcting for traits that depend on the genotype removes part of the genetic signal.


No covariates were fitted in the single occurrence analysis.

<p>&nbsp;</p>

### Outlier warnings

The following table shows a summary about a percent of outliers found it.

<!--html_preserve--><div class="datatables html-widget html-widget-output shiny-report-size html-fill-item" id="qaStaApp_1-outd8e43f850b07107f" style="width:100%;height:auto;"></div><!--/html_preserve-->

<p>&nbsp;</p>

### References on methods used

Tukey, J. W. (1977). Exploratory Data Analysis. Section 2C.

McGill, R., Tukey, J. W. and Larsen, W. A. (1978). Variations of box plots. The American Statistician, 32, 12–16. doi:10.2307/2683468.

Velleman, P. F. and Hoaglin, D. C. (1981). Applications, Basics and Computing of Exploratory Data Analysis. Duxbury Press.


<p>&nbsp;</p>





