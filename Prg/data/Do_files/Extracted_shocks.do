
*******************************************************************************
* this file extract shocks to be plotted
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
local varname1 "rgvt2" //"rinvgvt" //"rconsgvt2" // "rgvt2"
local shock "rgvt"
local varname "F0`shock'"    


keep yq recess unemp index year quarter dlnF0pgdp dlnpgdp dlnF0RGDP lnrgdppercap_new_sa ///
ln`varname1'percap_new_sa dln`varname' dlnrtaxpercap_sna dlnrgdppercap dln`varname1'percap dlnrcons2percap  dlnrinvpercap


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



******* VAR shocks plot with indicator ZLB period ************

drop if index_all!=1
drop if yq<1980
drop if yq>2014.25
sum yq

**************** Baseline shocks************************************************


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
	foreach var in dlnrgdppercap dlnrtaxpercap dln`varname1'percap dln`varname'percap unemp {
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
L1unempnozlb L2unempnozlb L3unempnozlb L4unempnozlb, noconstant

predict shock, res

label var shock "Shock with Expectations"

export excel  yq shock  using ///
 "`dir10'results.xlsx", sheet("shocks")  firstrow(variables) sheetreplace 
