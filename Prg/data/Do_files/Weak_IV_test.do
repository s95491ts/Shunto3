
*******************************************************************************
* THIS FILE RUNS testing weak IV to report to the paper
*******************************************************************************

capture log close
set logtype text
graph drop _all

local dir1 : pwd


local dir4 "`dir1'/Data/"

local dir10 "`dir1'/Results/"

set more off
set linesize 100
set matsize 5000

**** initializing dataset

import excel using "`dir4'Japan_recession_oecd_fred.xlsx",  cellrange("A1:D259")  clear firstrow

sort year quarter

tempfile tf1

save `tf1'.dta, replace

use "`dir4'jorda.dta", clear

sort year quarter

merge year quarter using `tf1'.dta

drop _merge
    
local maxhorizon 16 /* total horizons considered */

local maxlags 4  /* number of lags included in regressors RHS/controlled variables */

local numdepvar 2  /* number of dependent variables */

local maxhor_less1 = `maxhorizon' - 1  /* accounts for fact that we start at horiz = 0 */

local n = `numdepvar'*`maxhorizon'  /* cross-sectional dimension of created panel */

local nless1 = `n' - 1  /* number of duplicate datasets to create for panel */
 
 * choose variable
local varname1 "rgvt2" 
local shock "rgvt"
local varname "F0`shock'"   

* create the variables of interest from the raw data;

keep yq recess unemp index year quarter dlnF0pgdp dlnpgdp dlnF0RGDP ///
 lnrgdppercap_new_sa ln`varname1'percap_new_sa dln`varname' dlnrtaxpercap_sna ///
 dlnrgdppercap dln`varname1'percap dlnrcons2percap  dlnrinvpercap


gen index_norm=1 if yq>=1980 & yq  <1995.75
gen index_zlb=1 if yq>=1995.75 & yq<=2014.25
gen index_all=1 if index_norm~=. | index_zlb~=.

replace unemp=unemp/100

drop if yq<1980
drop if index_all!=1

gen state=index_zlb
replace state=0 if state==.

sort yq
drop index
gen index=_n
tsset index


preserve

********************************************************************************
**************** Baseline Multiplier for Y *************************************
local dependentvariable output


foreach state in zlb norm { 

//local state zlb
drop if index_`state'==.

sum yq


**************** Baseline shocks************************************************
* with expectations
reg dln`varname1'percap dln`varname' L(1/4).dln`varname1'percap  L(1/4).dlnrgdppercap L(1/4).dlnrtaxpercap_sna  L(1/4).unemp

predict shock, res

label var shock "Shock with Expectations"

*** quartic variables
gen t = _n
gen t2 = t^2
gen t3 = t^3
gen t4 = t^4



*** making RHS variables
forv h=0(1)`maxhor_less1' {
	gen drgdp`h'=(exp(F`h'.lnrgdppercap_new_sa)- exp(L1.lnrgdppercap_new_sa))/exp(L1.lnrgdppercap_new_sa)
	gen drgvt`h'=(exp(F`h'.ln`varname1'percap_new_sa)-exp(L1.ln`varname1'percap_new_sa))/exp(L1.lnrgdppercap_new_sa)

}
//drop if drgdp15==.


gen drgdp0_sum=drgdp0
gen drgvt0_sum=drgvt0

forv h=1(1)`maxhor_less1' {
	local k=`h'-1
	gen drgdp`h'_sum = drgdp`k'_sum+drgdp`h'
	gen drgvt`h'_sum = drgvt`k'_sum+drgvt`h'

}


* multiplier
forv h=0(1)`maxhor_less1' {

*ivregress 2sls drgdp`h'_sum (drgvt`h'_sum = shock) L(1/4).dln`varname1'percap  L(1/4).dlnrgdppercap L(1/4).dlnrtaxpercap_sna  L(1/4).unemp, ///
 *vce(hac nwest 4) first
 ivreg2 drgdp`h'_sum (drgvt`h'_sum = shock) L(1/4).dln`varname1'percap  L(1/4).dlnrgdppercap L(1/4).dlnrtaxpercap_sna  L(1/4).unemp, ///
 robust bw(auto) ffirst

 			* save estimates
			gen b_`state'`h' = _b[drgvt`h'_sum]
			gen se_b_`state'`h' = _se[drgvt`h'_sum]
			
 weakivtest, level(0.1)
			gen critvalue_`state'`h'=r(c_TSLS_10) 
			gen Fstats_`state'`h'=r(F_eff)
}
gen id=1

collapse Fstats_`state'* critvalue_`state'* b_`state'* se_b_`state'*  , by (id)

reshape long Fstats_`state' critvalue_`state' b_`state' se_b_`state' , i(id) j(horizon)

list critvalue_* Fstats_* horizon

export excel horizon critvalue_* Fstats_*  using "`dir10'results.xlsx", ///
sheet("`dependentvariable'_`state'_ivtest")  firstrow(variables) sheetreplace 



restore, preserve

}


