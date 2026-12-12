*==================================================================
* ECON1172 Introductory Econometrics - Part A, questions (v) and (vi)
* Country: Mauritius, annual data 1995-2025 (World Bank WDI)
* Run from the same folder as mauritius_wdi.dta
*==================================================================

clear all
set more off
capture log close

log using "PartA_v_vi_results.log", replace text

use "mauritius_wdi.dta", clear
tsset year, yearly

gen lnC = ln(C)
gen lnY = ln(Y)
gen d2020 = (year == 2020)
label variable d2020 "COVID dummy (1 in 2020, 0 otherwise)"


*==================================================================
* (v) INTERPRETATION - main model from part (iv)
*==================================================================
regress D.lnC D.lnY D.rint
estimates store main_ols

* Is the income elasticity equal to one?
test D.lnY = 1


*==================================================================
* (vi) HETEROSKEDASTICITY AND AUTOCORRELATION TESTS
*==================================================================

* --- Main model (still the last regression run) ---
* Heteroskedasticity. H0: constant error variance
estat hettest
estat imtest, white

* Autocorrelation. H0: no serial correlation
estat bgodfrey, lags(1)
estat dwatson

* Re-estimate with heteroskedasticity-robust standard errors
regress D.lnC D.lnY D.rint, vce(robust)
estimates store main_robust


* --- Model with the 2020 dummy ---
regress D.lnC D.lnY D.rint d2020
estimates store covid_ols

estat hettest
estat imtest, white
estat bgodfrey, lags(1)
estat dwatson

* Autocorrelation found -> Newey-West standard errors
* (robust to both heteroskedasticity and autocorrelation)
newey D.lnC D.lnY D.rint d2020, lag(1)
estimates store covid_newey


* --- All four side by side ---
estimates table main_ols main_robust covid_ols covid_newey, ///
    b(%9.4f) se(%9.4f) stats(N r2) ///
    title("OLS vs robust standard errors, Mauritius 1996-2025")

log close
