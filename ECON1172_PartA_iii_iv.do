*==================================================================
* ECON1172 Introductory Econometrics - Part A, questions (iii) and (iv)
* Country: Mauritius, annual data 1995-2025 (World Bank WDI)
*
*   C = Households and NPISHs final consumption expenditure
*       (constant 2015 US$)               [NE.CON.PRVT.KD]
*   Y = GDP (constant 2015 US$)           [NY.GDP.MKTP.KD]
*   i = Real interest rate (%)            [FR.INR.RINR]  -> variable rint
*==================================================================

clear all
set more off
capture log close

* Change this to the folder where mauritius_wdi.dta is saved
* cd "C:\Users\yourname\Documents\ECON1172"

log using "PartA_iii_iv_results.log", replace text

use "mauritius_wdi.dta", clear
tsset year, yearly

*------------------------------------------------------------------
* Variables
*------------------------------------------------------------------
gen lnC = ln(C)
gen lnY = ln(Y)
label variable lnC "ln consumption"
label variable lnY "ln GDP"

gen d2020 = (year == 2020)
label variable d2020 "COVID dummy (1 in 2020, 0 otherwise)"


*==================================================================
* (iii) AUGMENTED DICKEY-FULLER TESTS
*
* H0: the variable has a unit root (non-stationary)
* Reject H0 if Z(t) is more negative than the 5% critical value
* (equivalently, MacKinnon p-value < 0.05)
*
* Levels:  lnC and lnY trend upwards -> trend + intercept
*          rint has no upward trend -> intercept only
* Differences: intercept only
* One lag of the differenced term (annual data, about 30 obs)
*==================================================================

* --- Levels ---
dfuller lnC, trend lags(1)
dfuller lnY, trend lags(1)
dfuller rint, lags(1)

* --- First differences ---
dfuller D.lnC, lags(1)
dfuller D.lnY, lags(1)
dfuller D.rint, lags(1)

* --- Robustness: same tests with no lags (conclusions unchanged) ---
dfuller lnC, trend lags(0)
dfuller lnY, trend lags(0)
dfuller rint, lags(0)
dfuller D.lnC, lags(0)
dfuller D.lnY, lags(0)
dfuller D.rint, lags(0)

* Result: lnC, lnY and rint are all non-stationary in levels and
* stationary in first differences, i.e. all three are I(1).


*==================================================================
* (iv) OLS ESTIMATION
*==================================================================

* --- For comparison only: levels regression (spurious) ---
* All three variables are I(1), so this regression is not valid.
regress lnC lnY rint
estimates store levels

* Engle-Granger check: are the levels residuals stationary?
* If they are not, the variables are not cointegrated and the
* levels regression is spurious. Compare Z(t) with Engle-Granger
* critical values (about -3.7 at 5% for this model), not the
* critical values dfuller prints.
predict ehat, residuals
dfuller ehat, noconstant lags(1)

* --- MAIN MODEL: equation (1) with stationary variables ---
* D.lnC is approximately consumption growth, D.lnY GDP growth,
* D.rint the change in the real interest rate (percentage points)
regress D.lnC D.lnY D.rint
estimates store main

* --- Robustness: add the 2020 COVID dummy ---
regress D.lnC D.lnY D.rint d2020
estimates store covid

* --- Results side by side ---
estimates table levels main covid, b(%9.4f) se(%9.4f) ///
    stats(N r2 r2_a F) title("OLS estimates, Mauritius 1995-2025")

log close
