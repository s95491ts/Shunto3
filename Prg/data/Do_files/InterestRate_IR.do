
*******************************************************************************
* THIS FILE RUNS to create baseline results for INTERET RATES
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

import excel using "`dir4'interest_rate_all.xlsx",  cellrange("A2:D262")  clear firstrow

rename 有担レート翌日物a月平均b金利 intrate0 //overnight rate

sort year quarter

tempfile tf1

save `tf1'.dta, replace

import excel using "`dir4'haver.xlsx",  sheet("Sheet2") cellrange("A2:E246")  clear firstrow
gen year=A
drop if C==.
replace year=A[_n-1] if A[_n-1]!=.
replace year=year[_n-1] if year==.
rename quarter yield10
replace yield10 = yield10/100

sort year
by year: gen quarter=_n

keep year quarter yield*

  sort year quarter

merge year quarter using `tf1'.dta

drop _merge
  sort year quarter

save `tf1'.dta, replace

 import excel using "`dir4'haver.xlsx",  sheet("Sheet1") cellrange("A2:E226")  clear firstrow
gen year=A
drop if C==""
replace year=A[_n-1] if A[_n-1]!=.
replace year=year[_n-1] if year==.
destring month C D quarter, replace force
egen yield10c=rmean(month C D)

drop quarter

//rename quarter yield10c
replace yield10 = yield10c/100

sort year
by year: gen quarter=_n

keep year quarter yield*

  sort year quarter

merge year quarter using `tf1'.dta

drop _merge
  sort year quarter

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
local varname1 "rgvt2" //"rinvgvt" //"rconsgvt2" // "rgvt2"
local shock "rgvt"
local varname "F0`shock'"    

** STEP 2: CREATE THE VARIABLES OF INTEREST FROM THE RAW DATA;

keep yq unemp index year quarter intrate0 intrate5 yield* lnpgdppercap dlnF0pgdp ///
dlnpgdp dlnF0RGDP ///
lnrgdppercap_new_sa ln`varname1'percap_new_sa dln`varname' dlnrtaxpercap_sna ///
dlnrgdppercap dln`varname1'percap dlnrcons2percap  dlnrinvpercap lnrcons2percap_new_sa lnrinvpercap_new_sa

replace intrate0=intrate0/100
replace intrate5=intrate5/100



gen index_norm=1 if yq>=1980 & yq  <1995.75
gen index_zlb=1 if yq>=1995.75 & yq<=2014.25
gen index_all=1 if index_norm~=. | index_zlb~=.
replace unemp=unemp/100
//drop if yq<1980
//drop if index_all!=1

gen state=index_zlb
replace state=0 if state==.

sort yq
drop index
gen index=_n
tsset index


preserve


foreach dependentvariable  in intrate0  yield10  {

foreach state in zlb norm { 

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

*** making RHS variables
forv h=0(1)`maxhor_less1' {
	gen drgdp`h'= F`h'.`dependentvariable'  
	gen drgvt`h'=(exp(F`h'.ln`varname1'percap_new_sa)-exp(L1.ln`varname1'percap_new_sa))/exp(L1.lnrgdppercap_new_sa)

}

* Impulse responses
forv h=0(1)`maxhor_less1' {
	ivreg2 drgdp`h' shock   L(1/4).dln`varname1'percap  L(1/4).dlnrgdppercap ///
		L(1/4).intrate5 L(1/4).`dependentvariable'  L(1/4).dlnpgdppercap t t2 ///
		L(1/4).dlnrtaxpercap_sna  L(1/4).unemp, robust bw(auto)
	gen iry_`state'`h'=_b[shock]
	gen se_iry_`state'`h'=_se[shock]
	ivreg2 drgvt`h' shock  L(1/4).dln`varname1'percap  L(1/4).dlnrgdppercap  ///
		L(1/4).intrate5 L(1/4).`dependentvariable' L(1/4).dlnpgdppercap t t2 ///
		L(1/4).dlnrtaxpercap_sna  L(1/4).unemp, robust bw(auto)
	gen irg_`state'`h'=_b[shock]
	gen se_irg_`state'`h'=_se[shock]

}


gen drgdp0_sum=drgdp0
gen drgvt0_sum=drgvt0

forv h=1(1)`maxhor_less1' {
	local k=`h'-1
	gen drgdp`h'_sum = drgdp`k'_sum+drgdp`h'
	gen drgvt`h'_sum = drgvt`k'_sum+drgvt`h'

}
* multiplier
forv h=0(1)`maxhor_less1' {

ivreg2 drgdp`h'_sum (drgvt`h'_sum = shock) L(1/4).dln`varname1'percap  L(1/4).dlnrgdppercap L(1/4).dlnrtaxpercap_sna ///
 		L(1/4).intrate5   L(1/4).`dependentvariable' L(1/4).dlnpgdppercap t t2 ///
		L(1/4).unemp, ///
		robust bw(auto)  first

 			* save estimates
			gen b_`state'`h' = _b[drgvt`h'_sum]
			gen se_b_`state'`h' = _se[drgvt`h'_sum]
}
gen id=1

collapse b_`state'* se_b_`state'* iry_`state'* irg_`state'* se_iry_`state'* se_irg_`state'* , by (id)

reshape long b_`state' se_b_`state' iry_`state' se_iry_`state' irg_`state' se_irg_`state' , i(id) j(horizon)

foreach vari in iry irg {
loc crap=irg[1]
 // normalize
 replace `vari'_`state'=`vari'_`state'/`crap'
 replace se_`vari'_`state'=se_`vari'_`state'/`crap'
}

foreach vari in b iry irg {
gen `vari'_`state'low1=`vari'_`state'-1*se_`vari'_`state'
gen `vari'_`state'high1=`vari'_`state'+1*se_`vari'_`state'
gen `vari'_`state'low2=`vari'_`state'-1.645*se_`vari'_`state'
gen `vari'_`state'high2=`vari'_`state'+1.645*se_`vari'_`state'

}

export excel horizon b_`state'* se_b_`state'* iry_`state'* irg_`state'* se_ir*  using "`dir10'results.xlsx", ///
sheet("`dependentvariable'_`state'")  firstrow(variables) sheetreplace 

restore, preserve

}



}

