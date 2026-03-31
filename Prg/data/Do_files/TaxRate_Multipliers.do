
*******************************************************************************
* This file creates results for multipliers of tax rate in the normal period
* and the ZLB period
* It also computes the difference of the multipliers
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
  
/*
import excel using "`dir4'Japan_data.xls",  firstrow sheet("taxUTokyo") clear 

sort year quarter

merge year quarter using `tf1'.dta

drop _merge
sort year quarter
sort yq
save `tf1'.dta, replace


import delimited using "`dir4'Watanabe_data_transformation_sa.csv", clear 
keep yq total_sa

rename total tax_watanabe
sort yq

merge yq using `tf1'.dta

drop _merge
sort year quarter

save `tf1'.dta, replace
*/

use "`dir4'jorda.dta", clear

sort year quarter

merge year quarter using `tf1'.dta

drop _merge

gen ngdp=exp(lnrgdppercap_new_sa)*pgdp_new_nsa_d11*pop
gen ntax=exp(lnrtaxpercap_new)*pop*pgdp_new_nsa_d11
gen taxrate=ntax/ngdp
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

gen dlnippercap=ln(ip) - ln(ip[_n-1]) - dlnpop


** STEP 2: CREATE THE VARIABLES OF INTEREST FROM THE RAW DATA;

keep yq  taxrate* lnrtaxpercap_sna  ///
 recess unemp index year quarter lnrconspercap* dlnrconspercap*  ///
  dlnF0pgdp dlnip dlnpgdp dlnF0RGDP  lnrgdppercap_new_sa ln`varname1'percap_new_sa dln`varname' /// 
 dlnrtaxpercap_sna dlnrgdppercap dln`varname1'percap dlnrcons2percap  dlnrinvpercap dlnrgvtpercap lnrgvtpercap_new_sa



gen index_norm=1 if yq>=1980 & yq  <1995.75
gen index_zlb=1 if yq>=1995.75 & yq<=2014.25
gen index_all=1 if index_norm~=. | index_zlb~=.

*drop if yq<1980
*drop if index_all!=1

gen state=index_zlb
replace state=0 if state==.

sort yq
drop index
gen index=_n
tsset index

preserve

****************** tax rate *************************************************

local dependentvariable taxrate


foreach state in zlb norm { 
gen dln`dependentvariable'percap=taxrate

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

*** making RHS variables
forv h=0(1)`maxhor_less1' {
	gen drgdp`h'=F`h'.`dependentvariable' - L1.`dependentvariable' 
	gen drgvt`h'=(exp(F`h'.ln`varname1'percap_new_sa)-exp(L1.ln`varname1'percap_new_sa))/exp(L1.lnrgdppercap_new_sa)

}

* Impulse responses
forv h=0(1)`maxhor_less1' {
	ivreg2 drgdp`h' shock   L(1/4).dln`varname1'percap  L(1/4).dlnrgdppercap ///
		L(1/4).dlnrtaxpercap_sna  L(1/4).unemp, robust bw(auto)
	gen iry_`state'`h'=_b[shock]
	gen se_iry_`state'`h'=_se[shock]
	ivreg2 drgvt`h' shock  L(1/4).dln`varname1'percap  L(1/4).dlnrgdppercap  ///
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




********** Difference in Multipliers ********************************


*******************************************************************************

drop if index_all!=1
drop if yq<1980
drop if yq>2014.25
sum yq

**************** Baseline shocks************************************************
gen dln`dependentvariable'percap=taxrate


*** quartic variables
gen t = _n
gen t2 = t^2
gen t3 = t^3
gen t4 = t^4

*** making RHS variables
forv h=0(1)`maxhor_less1' {
	gen drgdp`h'=F`h'.`dependentvariable' - L1.`dependentvariable' 
	gen drgvt`h'=(exp(F`h'.ln`varname1'percap_new_sa)-exp(L1.ln`varname1'percap_new_sa))/exp(L1.lnrgdppercap_new_sa)
}



* CREATE NONLINEAR VARIABLES;

gen constant = 1
 
gen constantzlb = constant*L.state
gen constantnozlb = constant*(1-L.state)

gen dln`varname'percapzlb = dln`varname'percap*L.state
gen dln`varname'percapnozlb = dln`varname'percap*(1-L.state)


gen drgdp0_sum=drgdp0
gen drgvt0_sum=drgvt0

forv h=1(1)`maxhor_less1' {
	local k=`h'-1
	gen drgdp`h'_sum = drgdp`k'_sum+drgdp`h'
	gen drgvt`h'_sum = drgvt`k'_sum+drgvt`h'

}

forv h=0(1)`maxhor_less1' {
	gen drgvt`h'_sumzlb=drgvt`h'_sum*L.state
	gen drgvt`h'_sumnozlb=drgvt`h'_sum*(1-L.state)
}

forv i=1(1)`maxlags' {
	foreach var in dln`dependentvariable'percap dlnrgdppercap dlnrtaxpercap dln`varname1'percap dln`varname'percap unemp {
		gen L`i'`var'=L`i'.`var	'
		gen L`i'`var'zlb=L`i'.`var'*L.state
		gen L`i'`var'nozlb=L`i'.`var'*(1-L.state)
		
	}
}


* with expectations
reg dln`varname1'percap dln`varname'percapzlb dln`varname'percapnozlb ///
L1dln`varname1'percapzlb L2dln`varname1'percapzlb L3dln`varname1'percapzlb L4dln`varname1'percapzlb ///
L1dln`varname1'percapnozlb L2dln`varname1'percapnozlb L3dln`varname1'percapnozlb L4dln`varname1'percapnozlb ///
L1dlnrgdppercapzlb L2dlnrgdppercapzlb L3dlnrgdppercapzlb L4dlnrgdppercapzlb ///
L1dlnrgdppercapnozlb L2dlnrgdppercapnozlb L3dlnrgdppercapnozlb L4dlnrgdppercapnozlb ///
L1dlnrtaxpercapzlb L2dlnrtaxpercapzlb L3dlnrtaxpercapzlb L4dlnrtaxpercapzlb ///
L1dlnrtaxpercapnozlb L2dlnrtaxpercapnozlb L3dlnrtaxpercapnozlb L4dlnrtaxpercapnozlb ///
constantzlb constantnozlb ///
L1unempzlb L2unempzlb L3unempzlb L4unempzlb ///
L1unempnozlb L2unempnozlb L3unempnozlb L4unempnozlb ///
, noconstant

predict shock, res

label var shock "Shock with Expectations"



gen shockzlb=shock*L.state
gen shocknozlb=shock*(1-L.state)


forv h=0(1)`maxhor_less1' {

ivreg2 drgdp`h'_sum (drgvt`h'_sumzlb drgvt`h'_sumnozlb = shockzlb shocknozlb)  /// 
L1dln`varname1'percapzlb L2dln`varname1'percapzlb L3dln`varname1'percapzlb L4dln`varname1'percapzlb ///
L1dln`varname1'percapnozlb L2dln`varname1'percapnozlb L3dln`varname1'percapnozlb L4dln`varname1'percapnozlb ///
L1dlnrgdppercapzlb L2dlnrgdppercapzlb L3dlnrgdppercapzlb L4dlnrgdppercapzlb ///
L1dlnrgdppercapnozlb L2dlnrgdppercapnozlb L3dlnrgdppercapnozlb L4dlnrgdppercapnozlb ///
L1dlnrtaxpercapzlb L2dlnrtaxpercapzlb L3dlnrtaxpercapzlb L4dlnrtaxpercapzlb ///
L1dlnrtaxpercapnozlb L2dlnrtaxpercapnozlb L3dlnrtaxpercapnozlb L4dlnrtaxpercapnozlb ///
constantzlb constantnozlb ///
L1unempzlb L2unempzlb L3unempzlb L4unempzlb ///
L1unempnozlb L2unempnozlb L3unempnozlb L4unempnozlb ///
 , robust bw(auto) first noconstant

	foreach state in zlb nozlb {
 	gen b_`state'`h'=_b[drgvt`h'_sum`state']
	gen se_`state'`h'=_se[drgvt`h'_sum`state']
	}

 test drgvt`h'_sumzlb=drgvt`h'_sumnozlb

	* save estimates
	gen p_diff`h'=r(p)

}
	gen id=1

	collapse p_diff* b_* se_* , by (id)

reshape long p_diff b_zlb b_nozlb se_zlb se_nozlb, i(id) j(horizon)
	
foreach state in zlb nozlb {
	gen b_`state'low1=b_`state'-1*se_`state'
	gen b_`state'high1=b_`state'+1*se_`state'
	gen b_`state'low2=b_`state'-1.645*se_`state'
	gen b_`state'high2=b_`state'+1.645*se_`state'
	gen b_`state'low3=b_`state'-2*se_`state'
	gen b_`state'high3=b_`state'+2*se_`state'
	

}



export excel horizon p_diff b_zlb* se_zlb b_nozlb* se_nozlb using "`dir10'results.xlsx", ///
 sheet("`dependentvariable'_diff")  firstrow(variables) sheetreplace 



