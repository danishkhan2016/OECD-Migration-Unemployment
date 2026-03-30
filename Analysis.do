/*
================================================================================
Project: Impact of Net Migration on Youth Unemployment in OECD Countries
Author: Danish Khan
Course: ECO 485
Date: March 2026

Description: 
This Stata script performs panel data analysis on 38 OECD countries spanning 
from 1991 to 2024 (1,292 observations). The analysis examines the economic 
impact of net migration rates on youth unemployment (ages 15-24) while 
controlling for GDP growth, inflation, real wages, and trade openness. 

Methodology includes:
- Descriptive statistics and correlation matrices
- Bivariate visual diagnostics (scatter & linear fit)
- Cochrane-Orcutt transformation for serial correlation (AR(1))
- Panel Fixed Effects (FE) and Least Squares Dummy Variable (LSDV) regressions
================================================================================
*/

clear all
set more off

// -----------------------------------------------------------------------------
// 1. DATA PREPARATION & DESCRIPTIVE STATISTICS
// -----------------------------------------------------------------------------
* Load the cleaned dataset (Update path as necessary)
* use "C:\path\to\your\eco485_cleaned_panel_data.dta", clear

* Declare the dataset as panel data (country_id = entity, Year = time)
xtset country_id Year

* Generate descriptive statistics for all primary variables
summarize YUNEMP MIG_Rate GDP INF Wage Trade Year


// -----------------------------------------------------------------------------
// 2. CORRELATION MATRIX
// -----------------------------------------------------------------------------
* Check for multicollinearity among independent variables
pwcorr YUNEMP MIG_Rate GDP INF Wage Trade, sig


// -----------------------------------------------------------------------------
// 3. BIVARIATE SCATTER PLOTS (VISUAL DIAGNOSTICS)
// -----------------------------------------------------------------------------
* Generate scatter plots with lines of best fit to preview raw relationships
twoway (scatter YUNEMP MIG_Rate, mcolor(gs10) msize(small)) ///
       (lfit YUNEMP MIG_Rate, lcolor(red)), ///
       title("Migration Rate") legend(label(1 "YUNEMP") label(2 "Fitted values")) name(graph1, replace)

twoway (scatter YUNEMP GDP, mcolor(gs10) msize(small)) ///
       (lfit YUNEMP GDP, lcolor(red)), ///
       title("GDP Growth") legend(label(1 "YUNEMP") label(2 "Fitted values")) name(graph2, replace)

twoway (scatter YUNEMP INF, mcolor(gs10) msize(small)) ///
       (lfit YUNEMP INF, lcolor(red)), ///
       title("Inflation") legend(label(1 "YUNEMP") label(2 "Fitted values")) name(graph3, replace)

twoway (scatter YUNEMP Wage, mcolor(gs10) msize(small)) ///
       (lfit YUNEMP Wage, lcolor(red)), ///
       title("Real Wage") legend(label(1 "YUNEMP") label(2 "Fitted values")) name(graph4, replace)

twoway (scatter YUNEMP Trade, mcolor(gs10) msize(small)) ///
       (lfit YUNEMP Trade, lcolor(red)), ///
       title("Trade Openness") legend(label(1 "YUNEMP") label(2 "Fitted values")) name(graph5, replace)

* Combine all visual diagnostics into a single master dashboard
graph combine graph1 graph2 graph3 graph4 graph5, title("Youth Unemployment vs. Economic Indicators")


// -----------------------------------------------------------------------------
// 4. AUTOCORRELATION DIAGNOSTIC (COCHRANE-ORCUTT)
// -----------------------------------------------------------------------------
* Sort data by panel identifiers before running the test
sort country_id Year

* Test for AR(1) serial correlation (Severe positive autocorrelation identified)
prais YUNEMP MIG_Rate GDP INF Wage Trade Year, corc


// -----------------------------------------------------------------------------
// 5. PANEL REGRESSION MODELS (ROBUSTNESS CHECKS)
// -----------------------------------------------------------------------------

* Model 1: Base Fixed Effects with cluster-robust standard errors
xtreg YUNEMP MIG_Rate GDP INF Wage Trade, fe vce(robust)

* Model 2: Two-Way Fixed Effects (Testing year-by-year global shocks)
xtreg YUNEMP MIG_Rate GDP INF Wage Trade i.Year, fe vce(robust)

* Model 3: Fixed Effects with Continuous Linear Time Trend
xtreg YUNEMP MIG_Rate GDP INF Wage Trade Year, fe vce(robust)

* Model 4: Least Squares Dummy Variable (LSDV) Approach (Definitive Model)
* Explicitly computing country fixed effects to analyze structural baselines
regress YUNEMP MIG_Rate GDP INF Wage Trade Year i.country_id, vce(robust)


// -----------------------------------------------------------------------------
// 6. SAVE FINAL DATA
// -----------------------------------------------------------------------------
* Save final dataset
save "C:\Users\hp\Downloads\eco485_final_data_corrected.dta", replace

/*
================================================================================
END OF SCRIPT
================================================================================
*/
