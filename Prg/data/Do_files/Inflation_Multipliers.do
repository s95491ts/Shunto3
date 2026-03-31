
*******************************************************************************
* THIS FILE RUNS to create baseline results for Inflation and Expected Inflation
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
    import excel using "`dir4'JCER_short_term_forecast_ver2 newCPI.xlsx",  cellrange("A2:S1402")  clear firstrow

	gen yq=year+0.25*(quarter-1)
	 
	rename E L6
	rename F L5
	rename G L4
	rename H L3
	rename I L2
	rename J L1
	rename K F0
	rename L F1
	rename M F2
	rename N F3
	rename O F4 
	rename P F5
	rename Q F6 
	rename R F7 
	rename S F8

	destring F* L*, replace force 
	drop if var==""
	reshape wide L* F*, i(year quarter) j(var) string

    sort year quarter
 * get CPI
	replace F0CPI=F1CPI[_n-1] if F0CPI==.
	replace F1CPI=F2CPI[_n-1] if F1CPI==.
	replace F2CPI=F3CPI[_n-1] if F2CPI==.
	replace F3CPI=F4CPI[_n-1] if F3CPI==.
	
	gen dlnF0cpi = F0CPI/100
	gen dlnF04cpi=(F0CPI+F1CPI+F2CPI+F3CPI)/100
    gen dlnF04cpi_fw=dlnF04cpi[_n+1] // this is four quarter ahead forecast
  sort year quarter
  
  
  tempfile tf1
  
  save `tf1'.dta, replace

  
  import excel using "`dir4'Japan_recession_oecd_fred.xlsx",  cellrange("A1:D259")  clear firstrow

  sort year quarter
  
  merge year quarter using `tf1'.dta

      drop _merge
  sort year quarter

  save `tf1'.dta, replace
  
  
  import delimited using "`dir4'japan_correctCPI.csv",   clear 

  sort year quarter
  
  foreach var in cpi_core cpitotal cpi_short cpi_long {
	gen ln`var'=ln(`var'_sa)
	gen dln`var'=ln`var'-ln`var'[_n-1]
  
  }
  
  keep year quarter yq ln* dln*
    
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
  * generate 4q ahead forecast cumulative (F(t) G(t-4,t))
  gen dlnF0pgdp3= dlnF0pgdp + (dlnF1pgdp +dlnF2pgdp +dlnF3pgdp )/100
  gen dlnF04pgdp_fw=dlnF0pgdp3[_n+1] // this is four quarter ahead forecast
  gen dlnF0cpi_fw=dlnF0cpi[_n+1] // this is one quarter ahead forecast
  gen dlnF0pgdp_fw =dlnF0pgdp[_n+1] // this is 1 quarter ahead forecast of PGDP
  
keep yq recess dlnF0cpi dlnF0pgdp_fw dlnF0cpi_fw dlnF04cpi_fw dlnF04cpi unemp index year quarter  ///
    lnpgdppercap *fw *cpi* dlnF0pgdp intrate5 dlnpgdp dlnF0RGDP lnrgdppercap_new_sa ///
	ln`varname1'percap_new_sa dln`varname' dlnrtaxpercap_sna dlnrgdppercap dln`varname1'percap ///
	dlnrcons2percap  dlnrinvpercap lnrcons2percap_new_sa lnrinvpercap_new_sa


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


foreach dependentvariable in dlnF04cpi_fw dlnF0cpi_fw  dlnF04pgdp_fw dlnF0pgdp_fw dlnpgdp dlncpitotal dlncpi_core {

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
	gen drgdp`h'= F`h'.`dependentvariable'-L1.`dependentvariable'  
	gen drgvt`h'=(exp(F`h'.ln`varname1'percap_new_sa)-exp(L1.ln`varname1'percap_new_sa))/exp(L1.lnrgdppercap_new_sa)

}

* Impulse responses
forv h=0(1)`maxhor_less1' {
	ivreg2 drgdp`h' shock   L(1/4).dln`varname1'percap  L(1/4).dlnrgdppercap ///
		L(1/4).intrate5 L(1/4).`dependentvariable'  ///
		L(1/4).dlnrtaxpercap_sna  L(1/4).unemp, robust bw(auto)
	gen iry_`state'`h'=_b[shock]
	gen se_iry_`state'`h'=_se[shock]
	ivreg2 drgvt`h' shock  L(1/4).dln`varname1'percap  L(1/4).dlnrgdppercap  ///
		L(1/4).intrate5 L(1/4).`dependentvariable'  ///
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
 		L(1/4).intrate5   L(1/4).`dependentvariable'  ///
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

