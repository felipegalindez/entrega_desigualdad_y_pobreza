// PROYECTO FINAL DESIGUALDAD Y POBREZA 2026. FELIPE GALINDEZ
// DEFINO CD
//CD FELIPE
clear all
cd "C:\Users\nicus\OneDrive\Desktop\Stata"

* paquetes que vamos a usar (una sola vez)
ssc install ineqdeco
ssc install povdeco
ssc install conindex
*/
// LEO LOS ARCHIVOS EN CD
ls
// CARGO LAS BD
use "ECH_2025.dta", clear
//tab mes anio, missing
keep if mes <= 6 & !missing(mes)
//destring anio mes, replace ignore(" ")
tempfile ech_2025_s1
save `ech_2025_s1'


import delimited "ECH_S1_2026.csv", clear varnames(1) encoding(utf8)
destring anio mes, replace ignore(" ")


append using `ech_2025_s1', force
tab anio mes, missing


save "ECH_S1_2025_2026.dta", replace


//BD IPC




// este dataset es generado en el to.do llamado ipc_anual
// merge por año y mes


merge m:1 anio mes using "ipc_anual_hasta_2026.dta"
tab _merge		// todas las filas deben quedar en 3 (matched)
keep if _merge == 3
drop _merge
list anio mes ipc deflct
table anio mes, stat (mean deflct)


//resumen de la bd (cruda)
describe, short
// total personas por año
tab anio [w = w_sem]
// total hogares por año
tab anio [w=w_sem] if nper == 1

//1
//SEXO
capture drop mujer
generate mujer = ( e26  == 2)
label variable mujer "Sexo (Es mujer, Si, No)"
label define mujer 0 "Hombre" 1 "Mujer"
label values mujer mujer
tab mujer anio [aw = w_sem],missing col
//TRAMO EDAD
capture drop edad_tramos
gen edad_tramos = 1 if e27 < 7
replace edad_tramos = 2 if e27 >= 7
replace edad_tramos = 3 if e27 >= 18
replace edad_tramos = 4 if e27 >= 25
replace edad_tramos = 5 if e27 > 60
label variable edad_tramos "Tramos de edad"
label define edad_tramos 1 "<7" 2 "7-17" 3 "18-24" 4 "25-60" 5 ">60"
label values edad_tramos edad_tramos
tab edad_tramos anio [aw = w_sem], missing col
//SECUNDADIRA COMPLETA (PARA >=18 AÑOS)
capture drop secundaria_completa
gen secundaria_completa = .
replace secundaria_completa = 0 if e27 >=18
replace secundaria_completa = 1 if e201_1c == 1  | e201_1d == 1
label variable secundaria_completa "La persona termino la secundaria (tiene más de 18 años)"
label define secundaria_completa 0 "Incompleta" 1 "Completa"
label values secundaria_completa secundaria_completa
tab secundaria_completa anio [aw = w_sem], col


//NIVEL HOGAR, SI HAY MENORES Y MENORES DE 7 AÑOS
capture drop menor_edad_hogar
egen menor_edad_hogar = min(e27), by(anio mes id)
gen hogar_con_menor = 0
replace hogar_con_menor = 1 if menor_edad_hogar < 18
gen hogar_con_nino = 0
replace hogar_con_nino = 1 if menor_edad_hogar < 7
label variable hogar_con_menor "Hogar con al menos un menor de 18 años"
label define hogar_con_menor 0 "No tiene menores" 1 "Sí tiene menores"
label values hogar_con_menor hogar_con_menor
label variable hogar_con_nino "Hogar con al menos un menor de 7 años"
label define hogar_con_nino 0 "No tiene niños" 1 "Sí tiene niños"
label values hogar_con_nino hogar_con_nino
bysort anio:tab hogar_con_menor [aw = w_sem]
bysort anio:tab hogar_con_nino [aw = w_sem]
//PROPORCION NIÑOS DE LOS QUE TIENEN UN MENOR DE 7, DE LOS QUE TIENEN UN MENOR Y DEL TOTAL
tab hogar_con_nino anio [aw = w_sem] if nper == 1, missing col
tab hogar_con_nino anio [aw = w_sem] if nper == 1 & hogar_con_menor == 1, missing col

//2
//SEXO JEFE DEL HOGAR, PARA CADA HOGAR
label variable e30 "Relación de parentesco con el/la jefe/a de hogar"
label define e30 1 "Jefe/a de hogar" 2 "Esposo/a o compañero/a" 3 "Hijo/a de ambos" ///
4 "Hijo/a sólo del jefe/a" 5 "Hijo/a sólo del esposo/a o compañero/a" ///
6 "Yerno/nuera" 7 "Padre/madre" 8 "Suegro/a" 9 "Hermano/a" 10 "Cuñado/a" ///
11 "Nieto/a" 12 "Otro pariente" 13 "Otro no pariente" ///
14 "Servicio doméstico o familiar del mismo"
label values e30 e30
//bysort anio:tab e30 [aw = w_sem]
capture drop sexo_jefe_hogar
gen temp_sexo_jefe = mujer if e30 == 1 // ACA VA MUJER EN VEZ DE SEXO
egen sexo_jefe_hogar = max(temp_sexo_jefe), by(anio mes id) // tambien va anio
drop temp_sexo_jefe
label variable sexo_jefe_hogar "Sexo del/la jefe/a de hogar"
label values sexo_jefe_hogar mujer
tab sexo_jefe_hogar anio [aw = w_sem], missing col
//TIPOLOGIA SEXO_JEFE Y SI HAY MENORES
capture drop tipologia_sexo_menor
gen tipologia_sexo_menor = .
replace tipologia_sexo_menor = 1 if sexo_jefe_hogar == 0 & hogar_con_menor == 0
replace tipologia_sexo_menor = 2 if sexo_jefe_hogar == 0 & hogar_con_menor == 1
replace tipologia_sexo_menor = 3 if sexo_jefe_hogar == 1 & hogar_con_menor == 0
replace tipologia_sexo_menor = 4 if sexo_jefe_hogar == 1 & hogar_con_menor == 1
label variable tipologia_sexo_menor "Tipología según sexo de jefatura y presencia de menores"
label define lbl_tipologia 1 "Jefe hombre sin menores" 2 "Jefe hombre con menores"  3 "Jefa mujer sin menores" 4 "Jefa mujer con menores"
label values tipologia_sexo_menor lbl_tipologia
//bysort anio:tab tipologia_sexo_menor [w =w_sem]
// lo cambiamos a pedido del profe
bysort anio: tab sexo_jefe_hogar hogar_con_menor [aw = w_sem] if nper == 1, cell
//TIPOLOGIA SEXO_JEFE Y NIVEL_EDUCATIVO
capture drop tipologia_sexo_niveled
gen tipologia_sexo_niveled = .
replace tipologia_sexo_niveled = 1 if sexo_jefe_hogar == 0 & secundaria_completa == 0
replace tipologia_sexo_niveled = 2 if sexo_jefe_hogar == 0 & secundaria_completa  == 1
replace tipologia_sexo_niveled = 3 if sexo_jefe_hogar == 1 & secundaria_completa  == 0
replace tipologia_sexo_niveled = 4 if sexo_jefe_hogar == 1 & secundaria_completa  == 1
replace tipologia_sexo_niveled = . if secundaria_completa == .
label variable tipologia_sexo_niveled "Tipología según sexo de jefatura y presencia de menores"
label define tipologia_sexo_niveled 1 "Jefe hombre secundaria incompleta" 2 "Jefe hombre secunadaria completa"  3 "Jefa mujer secunadaria incompleta" 4 "Jefa mujer secundaria completa"
label values tipologia_sexo_niveled tipologia_sexo_niveled
//bysort anio:tab tipologia_sexo_niveled [w = w_sem], missing
//cambiamos a pedido del profe
bysort anio: tab sexo_jefe_hogar secundaria_completa [aw = w_sem] if nper == 1, cell 



//3
//ASCENDENCIA
label variable e29_1 "Ascendencia afro o negra"
label variable e29_2 "Ascendencia asiática o amarilla"
label variable e29_3 "Ascendencia blanca"
label variable e29_4 "Ascendencia indígena"
label variable e29_5 "Otra ascendencia"
label define sino 1 "Sí" 2 "No"
label values e29_1 e29_2 e29_3 e29_4 e29_5 sino


label variable e29_6 "Ascendencia principal"
label define e29_6 0 "No corresponde (una sola ascendencia)" 1 "Afro o negra" ///
2 "Asiática o amarilla" 3 "Blanca" 4 "Indígena" 5 "Otra"
label values e29_6 e29_6
tab anio e29_1 [aw = w_sem], col


capture drop declara_asc_afro_entre_otras
gen declara_asc_afro_entre_otras = 0
replace declara_asc_afro_entre_otras = 1 if e29_1 == 1


capture drop declara_asc_afro_principal
gen declara_asc_afro_principal = 0
replace declara_asc_afro_principal = 1 if e29_6 == 1 | (e29_1 == 1 & e29_6 == 0)


tab anio declara_asc_afro_entre_otras [aw=w_sem], col
tab anio declara_asc_afro_principal [aw=w_sem], col

// Total por año
// afro entre otras
quietly summarize declara_asc_afro_entre_otras [aw = w_sem] if anio == 2025
scalar total_afro_entre_otras_2025 = r(sum)
quietly summarize declara_asc_afro_entre_otras [aw = w_sem] if anio == 2026
scalar total_afro_entre_otras_2026 = r(sum)

// afro principal
quietly summarize declara_asc_afro_principal [aw = w_sem] if anio == 2025
scalar total_afro_2025 = r(sum)
quietly summarize declara_asc_afro_principal [aw = w_sem] if anio == 2026
scalar total_afro_2026 = r(sum)

// Relación por año
scalar cociente_2025 = total_afro_2025 / total_afro_entre_otras_2025
scalar cociente_2026 = total_afro_2026 / total_afro_entre_otras_2026

// Variación % por año
scalar var_pct_2025 = ((total_afro_entre_otras_2025 - total_afro_2025) / total_afro_entre_otras_2025) * 100
scalar var_pct_2026 = ((total_afro_entre_otras_2026 - total_afro_2026) / total_afro_entre_otras_2026) * 100


//2025
display "Total ascendencia afro entre otras (2025): " total_afro_entre_otras_2025
display "Total ascendencia afro principal (2025): " total_afro_2025
display "Cociente (Principal / Entre otras) (2025): " (total_afro_2025 / total_afro_entre_otras_2025)
display "Variación en % en relación a Desc. Afro entre otras (2025): " ((total_afro_entre_otras_2025 - total_afro_2025) / total_afro_entre_otras_2025) * 100 "%"

//2026
display "Total ascendencia afro entre otras (2026): " total_afro_entre_otras_2026
display "Total ascendencia afro principal (2026): " total_afro_2026
display "Cociente (Principal / Entre otras) (2026): " (total_afro_2026 / total_afro_entre_otras_2026)
display "Variación en % en relación a Desc. Afro entre otras (2026): " ((total_afro_entre_otras_2026 - total_afro_2026) / total_afro_entre_otras_2026) * 100 "%"


//estaria bueno meter todo eso en una tabla 


//4
//TIPO EMPLEO OCUPADAS (FORMAL - INFORMAL)
//tab anio pobpcoac [w = w_sem], cell
capture drop empleado
gen empleado = 0
replace empleado = 1 if pobpcoac == 2
replace empleado = . if e27 < 16
tab empleado anio [w=w_sem], missing col


label variable f82 "Aporta a la caja de jubilaciones en su empleo principal"
label variable f96 "Aporta a la caja de jubilaciones en su/s empleo/s secundario/s"
label define valtipoemp 1 "Aporta" 2 "No aporta"
label values f82 valtipoemp //aporta en el trabajo principal
label values f96 valtipoemp // aporta en el resto de trabajo
capture drop aporta
gen aporta = 0 if !missing(f82) | !missing(f96) 
replace aporta = 1 if f82 == 1 | f96 == 1
replace aporta = . if missing(f82) & missing(f96)
replace aporta = . if pobpcoac != 2
tab aporta anio [w = w_sem], missing col
//browse  empleado f82 f96 aporta


capture drop tipo_empleo
gen tipo_empleo = 0
replace tipo_empleo = 1 if aporta == 1 
replace tipo_empleo = . if aporta == .
label variable tipo_empleo "Tipo de empleo según aportes a una caja de jubilaciones"
label define tipo_empleo 0 "Informal" 1 "Formal", replace
label values tipo_empleo tipo_empleo
tab anio tipo_empleo [w=w_sem], row


//5
//INGRESO LABORAL DEFLACTADO



//ingreso deflactado por hogar y per capita deflactado

//ingreso laboral
capture drop ylab
capture drop ylab_def
gen ylab = pt4 if pt4 > 0
gen ylab_def = ylab * deflct
label variable ylab_def "Ingreso laboral deflactado"

//le pongo a todas las personas del hogar ylab (la suma de todos los ylab)
capture drop ylabh
capture drop ylabh_def
egen ylabh = total(ylab), by(anio mes id)
egen ylabh_def = total(ylab_def), by(anio mes id)
label variable ylabh "Total ingreso laboral del hogar deflactado"
label variable ylabh_def "Total ingreso laboral del hogar deflactado"

//ingreso per capita
capture drop ypc
capture drop ypc_def
gen ypc = yda_svl / ht19
gen ypc_def = ypc * deflct
label variable ypc "Ingreso per cápita"
label variable ypc_def "Ingreso per cápita deflactado"
//ingreso del hogar deflactado
capture drop yph
capture drop yph_def
egen yph = total(ypc), by(anio mes id)
egen yph_def = total(ypc_def), by(anio mes id)
label variable yph "Ingreso por hogar"
label variable yph_def "Ingreso por hogar deflactado"

// Proporción laborales dentro del hogar
capture drop prop_y
capture drop prop_y_def
gen prop_y = ylabh / yph
gen prop_y_def = ylabh_def / yph_def 
label variable prop_y "Proporción del ingreso laboral per çapita en el ingreso total del hogar"
label variable prop_y_def "Proporción del ingreso laboral per çapita deflactado en el ingreso total del hogar deflactado"

//Esta es la forma de expresar lo anterior
//Quintiles de yph_def y la media de: yph_def, ylabh_def, prop_y_def
capture drop quintil_ing
gen quintil_ing = .

xtile q_2025 = ypc_def [aw = w_sem] if anio == 2025 & e30 != 14, nq(5)
xtile q_2026 = ypc_def [aw = w_sem] if anio == 2026 & e30 != 14, nq(5)

replace quintil_ing = q_2025 if anio == 2025 & e30 != 14
replace quintil_ing = q_2026 if anio == 2026 & e30 != 14
drop q_2025 q_2026

label variable quintil_ing "Quintil de ingreso per capita deflactado del hogar"
tab quintil_ing anio [aw = w_sem], col

bysort anio: tabstat ypc_def ylabh_def prop_y_def [aw = w_sem], by(quintil_ing) stat(mean) format(%12.2f)

//6
//EDAD ENTRE 15 Y 24 QUE NO ESTUDIAN NI TRABAJAN

capture drop estudia_hoy
gen estudia_hoy = 0
replace estudia_hoy = 1 if e49 == 3
label variable estudia_hoy "Estudia actualmente"
label define estudia_hoy 0 "No" 1 "Si"
label values estudia_hoy estudia_hoy

capture drop entre_15_24
gen entre_15_24 = 0
replace entre_15_24 = 1 if e27 >= 15
replace entre_15_24 = 0 if e27 > 24

capture drop estudia_o_trabaja
gen estudia_o_trabaja = 0
replace estudia_o_trabaja = 1 if estudia_hoy == 1 
replace estudia_o_trabaja = 1 if pobpcoac == 2
replace estudia_o_trabaja = . if entre_15_24 == 0
label variable estudia_o_trabaja "Estudia o trabaja actualmente, con 15-24 años"
label define estudia_o_trabaja 0 "No estudia ni trabaja" 1 "Estudia o trabaja"
label values estudia_o_trabaja estudia_o_trabaja
tab estudia_o_trabaja anio [aw = w_sem], col

bysort anio:tab estudia_hoy empleado[aw=w_sem] if entre_15_24 == 1

//PROPORCION POR SEXO
total estudia_o_trabaja [w = w_sem], over(anio mujer)


//PROPORCION POR QUINTIL ingreso hogar (media)
xtile quintil_yph = yph_def [aw = w_sem], nq(5) 
table quintil_yph [aw = w_sem], stat(mean estudia_o_trabaja) nformat(%5.3f)
*/


//PARTE 2
//A
//CALCULO DE LA POBREZA
//fgt (0,1,2) incidencia, intensidad, severidad
//2025
capture drop lp_17deflct 
gen lp_17deflct = lp_17 * deflct
preserve
keep if anio == 2025
povdeco yph_def [aw = w_sem], varpline(lp_17deflct)
scalar fgt0_2025 = 100 * r(fgt0)
scalar fgt1_2025 = 100 * r(fgt1)
scalar fgt2_2025 = 100 * r(fgt2)
restore
//2026
preserve
keep if anio == 2026
povdeco yph_def [aw = w_sem], varpline(lp_17deflct)
scalar fgt0_2026 = 100 * r(fgt0)
scalar fgt1_2026 = 100 * r(fgt1)
scalar fgt2_2026 = 100 * r(fgt2)
restore
// imprime los resultados, difeerencias absolutas y relativas
forvalues a = 0/2 {
    scalar dif_fgt`a'     = fgt`a'_2026 - fgt`a'_2025
    scalar dif_fgt`a'_rel = 100 * dif_fgt`a' / fgt`a'_2025
    display "FGT(`a') -> 2025: " %6.2f fgt`a'_2025 ///
        " | 2026: " %6.2f fgt`a'_2026 ///
        " | Dif: " %6.2f dif_fgt`a' ///
		" | rel.%: " %6.1f dif_fgt`a'_rel
}


//B
//POBREZA POR SUBGRUPOS
// calculo variable dicotomica para identificar quien es pobre y hacer calculos mas facil
capture drop pobre_pct
gen pobre_pct = .
replace pobre_pct = 0   if yph_def >= lp_17 * deflct & !missing(yph_def, lp_17 * deflct)
replace pobre_pct = 100 if yph_def <  lp_17 * deflct & !missing(yph_def, lp_17 * deflct)

//POBREZA POR SUBGRUPOS
//mujer
tab mujer anio [aw = w_sem], sum(pobre_pct) nostandard nofreq
//edad_tramos
tab edad_tramos anio [aw = w_sem], sum(pobre_pct) nostandard nofreq
//secundaria_completa
tab secundaria_completa anio [aw = w_sem], sum(pobre_pct) nostandard nofreq
//hogar_con_menor
tab hogar_con_menor anio [aw = w_sem], sum(pobre_pct) nostandard nofreq
//hogar_con_nino
tab hogar_con_nino anio [aw = w_sem], sum(pobre_pct) nostandard nofreq
//sexo_jefe_hogar
tab sexo_jefe_hogar anio [aw = w_sem], sum(pobre_pct) nostandard nofreq
//tipologia_sexo_menor
tab tipologia_sexo_menor anio [aw = w_sem], sum(pobre_pct) nostandard nofreq
//tipologia_sexo_niveled
tab tipologia_sexo_niveled anio [aw = w_sem], sum(pobre_pct) nostandard nofreq
//declara_asc_afro_principal
tab declara_asc_afro_principal anio [aw = w_sem], sum(pobre_pct) nostandard nofreq
//declara_asc_afro_entre_otras
tab declara_asc_afro_entre_otras anio [aw = w_sem], sum(pobre_pct) nostandard nofreq
//empleado
tab empleado anio [aw = w_sem], sum(pobre_pct) nostandard nofreq
//tipo_empleo
tab tipo_empleo anio [aw = w_sem], sum(pobre_pct) nostandard nofreq
//quintil_ing
tab quintil_ing anio [aw = w_sem], sum(pobre_pct) nostandard nofreq


//Creo las variables para graficarlas
capture drop c_*
gen c_mujer     = (mujer == 1)                 if !missing(mujer)
gen c_menor7    = (edad_tramos == 1)           if !missing(edad_tramos)
gen c_7_17      = (edad_tramos == 2)           if !missing(edad_tramos)
gen c_18_24     = (edad_tramos == 3)           if !missing(edad_tramos)
gen c_25_60     = (edad_tramos == 4)           if !missing(edad_tramos)
gen c_mayor60   = (edad_tramos == 5)           if !missing(edad_tramos)
gen c_sec_comp  = (secundaria_completa == 1)   if !missing(secundaria_completa)
gen c_hog_menor = (hogar_con_menor == 1)       if !missing(hogar_con_menor)
gen c_hog_nino  = (hogar_con_nino == 1)        if !missing(hogar_con_nino)
gen c_jefa      = (sexo_jefe_hogar == 1)       if !missing(sexo_jefe_hogar)
gen c_jefe_sin  = (tipologia_sexo_menor == 1)  if !missing(tipologia_sexo_menor)
gen c_jefe_con  = (tipologia_sexo_menor == 2)  if !missing(tipologia_sexo_menor)
gen c_jefa_sin  = (tipologia_sexo_menor == 3)  if !missing(tipologia_sexo_menor)
gen c_jefa_con  = (tipologia_sexo_menor == 4)  if !missing(tipologia_sexo_menor)
gen c_afro      = (declara_asc_afro_principal == 1) if !missing(declara_asc_afro_principal)
gen c_informal  = (tipo_empleo == 0)           if !missing(tipo_empleo)

// Porcentaje de pobres en cada categoria, por anio
preserve
keep if pobre_pct == 100
collapse (mean) c_* [aw = w_sem], by(anio)
reshape long c_, i(anio) j(grupo) string
reshape wide c_, i(grupo) j(anio)
replace c_2025 = 100 * c_2025
replace c_2026 = 100 * c_2026

replace grupo = "Mujer"                       if grupo == "mujer"
replace grupo = "<7 anios"                    if grupo == "menor7"
replace grupo = "7-17 anios"                  if grupo == "7_17"
replace grupo = "18-24 anios"                 if grupo == "18_24"
replace grupo = "25-60 anios"                 if grupo == "25_60"
replace grupo = ">60 anios"                   if grupo == "mayor60"
replace grupo = "Secundaria completa (18+)"   if grupo == "sec_comp"
replace grupo = "Hogar con menores de 18"     if grupo == "hog_menor"
replace grupo = "Hogar con menores de 7"      if grupo == "hog_nino"
replace grupo = "Jefatura femenina"           if grupo == "jefa"
replace grupo = "Jefe hombre sin menores"     if grupo == "jefe_sin"
replace grupo = "Jefe hombre con menores"     if grupo == "jefe_con"
replace grupo = "Jefa mujer sin menores"      if grupo == "jefa_sin"
replace grupo = "Jefa mujer con menores"      if grupo == "jefa_con"
replace grupo = "Afrodescendiente (principal)" if grupo == "afro"
replace grupo = "Empleo informal (ocupados)"  if grupo == "informal"
//grafico todos los grupos en una gráfica: 
graph dot c_2025 c_2026, over(grupo, sort(1) descending label(labsize(small))) ///
    legend(order(1 "2025" 2 "2026")) ///
    ytitle("% de las personas pobres") ///
    title("Composicion de la pobreza por subgrupos")
graph export "composicion_pobres_subgrupos.png", replace width(1800)
restore

//C
//DESIGUALDAD
// RELACION POBREZA Y DESIGUALDAD

//2025
preserve
keep if anio == 2025
ineqdeco ypc_def [aw = w_sem]
scalar gini_2025 = r(gini)
scalar ge_0_2025  = r(ge0)
scalar ge_1_2025  = r(ge1)
scalar ge_2_2025  = r(ge2)
scalar atk05_2025 = r(ahalf)
scalar atk1_2025 = r(a1)
scalar atk2_2025 = r(a2)
restore

//2026
preserve
keep if anio == 2026
ineqdeco ypc_def [aw = w_sem]
scalar gini_2026 = r(gini)
scalar ge_0_2026  = r(ge0)
scalar ge_1_2026  = r(ge1)
scalar ge_2_2026  = r(ge2)
scalar atk05_2026 = r(ahalf)
scalar atk1_2026 = r(a1)
scalar atk2_2026 = r(a2)

restore

//2026 vs 2025
display "Gini     2025: " %6.4f gini_2025  " | 2026: " %6.4f gini_2026  " | Dif: " %6.4f (gini_2026 - gini_2025)

display "A(0.5)     2025: " %6.4f atk05_2025  " | 2026: " %6.4f atk05_2026  " | Dif: " %6.4f (atk05_2026 - atk05_2025)
display "A(1)     2025: " %6.4f atk1_2025  " | 2026: " %6.4f atk1_2026  " | Dif: " %6.4f (atk1_2026 - atk1_2025)
display "A(2)     2025: " %6.4f atk2_2025  " | 2026: " %6.4f atk2_2026  " | Dif: " %6.4f (atk2_2026 - atk2_2025)

display "GE(0)    2025: " %6.4f ge_0_2025  " | 2026: " %6.4f ge_0_2026  " | Dif: " %6.4f (ge_0_2026 - ge_0_2025)
display "GE(1)/Th 2025: " %6.4f ge_1_2025  " | 2026: " %6.4f ge_1_2026  " | Dif: " %6.4f (ge_1_2026 - ge_1_2025)
display "GE(2)    2025: " %6.4f ge_2_2025  " | 2026: " %6.4f ge_2_2026  " | Dif: " %6.4f (ge_2_2026 - ge_2_2025)


//Share por quintil, top 1% y 10% y Top 1% vs bottom 40
//2025
preserve
keep if anio == 2025
gen ypc_w_25 = ypc_def * w_sem

xtile q_25 = ypc_def [aw = w_sem], nq(5)
xtile c_25 = ypc_def [aw = w_sem], nq(100)

summarize ypc_w_25, meanonly
scalar tot_25 = r(sum)

summarize ypc_w_25 if q_25 == 1, meanonly
scalar sh_q1_25 = 100 * r(sum) / tot_25

summarize ypc_w_25 if q_25 == 2, meanonly
scalar sh_q2_25 = 100 * r(sum) / tot_25

summarize ypc_w_25 if q_25 == 3, meanonly
scalar sh_q3_25 = 100 * r(sum) / tot_25

summarize ypc_w_25 if q_25 == 4, meanonly
scalar sh_q4_25 = 100 * r(sum) / tot_25

summarize ypc_w_25 if q_25 == 5, meanonly
scalar sh_q5_25 = 100 * r(sum) / tot_25

summarize ypc_w_25 if c_25 > 90, meanonly
scalar sh_top10_25 = 100 * r(sum) / tot_25

summarize ypc_w_25 if c_25 == 100, meanonly
scalar sh_top1_25 = 100 * r(sum) / tot_25

summarize ypc_w_25 if c_25 <= 40, meanonly
scalar sh_bot40_25 = 100 * r(sum) / tot_25
restore

//2026
preserve
keep if anio == 2026
gen ypc_w_26 = ypc_def * w_sem

xtile q_26 = ypc_def [aw = w_sem], nq(5)
xtile c_26 = ypc_def [aw = w_sem], nq(100)

summarize ypc_w_26, meanonly
scalar tot_26 = r(sum)

summarize ypc_w_26 if q_26 == 1, meanonly
scalar sh_q1_26 = 100 * r(sum) / tot_26

summarize ypc_w_26 if q_26 == 2, meanonly
scalar sh_q2_26 = 100 * r(sum) / tot_26

summarize ypc_w_26 if q_26 == 3, meanonly
scalar sh_q3_26 = 100 * r(sum) / tot_26

summarize ypc_w_26 if q_26 == 4, meanonly
scalar sh_q4_26 = 100 * r(sum) / tot_26

summarize ypc_w_26 if q_26 == 5, meanonly
scalar sh_q5_26 = 100 * r(sum) / tot_26

summarize ypc_w_26 if c_26 > 90, meanonly
scalar sh_top10_26 = 100 * r(sum) / tot_26

summarize ypc_w_26 if c_26 == 100, meanonly
scalar sh_top1_26 = 100 * r(sum) / tot_26

summarize ypc_w_26 if c_26 <= 40, meanonly
scalar sh_bot40_26 = 100 * r(sum) / tot_26
restore
//Resultados
// display de quintiles y top1/top40 en 2025/2026
display "Q1  2025: " %5.1f sh_q1_25    " | 2026: " %5.1f sh_q1_26    " | Dif: " %5.1f (sh_q1_26 - sh_q1_25)
display "Q2  2025: " %5.1f sh_q2_25    " | 2026: " %5.1f sh_q2_26    " | Dif: " %5.1f (sh_q2_26 - sh_q2_25)
display "Q3  2025: " %5.1f sh_q3_25    " | 2026: " %5.1f sh_q3_26    " | Dif: " %5.1f (sh_q3_26 - sh_q3_25)
display "Q4  2025: " %5.1f sh_q4_25    " | 2026: " %5.1f sh_q4_26    " | Dif: " %5.1f (sh_q4_26 - sh_q4_25)
display "Q5  2025: " %5.1f sh_q5_25    " | 2026: " %5.1f sh_q5_26    " | Dif: " %5.1f (sh_q5_26 - sh_q5_25)
display "T10 2025: " %5.1f sh_top10_25 " | 2026: " %5.1f sh_top10_26 " | Dif: " %5.1f (sh_top10_26 - sh_top10_25)
display "T1  2025: " %5.1f sh_top1_25  " | 2026: " %5.1f sh_top1_26  " | Dif: " %5.1f (sh_top1_26 - sh_top1_25)

display "Top1 / Bot40  2025: " %5.2f (sh_top1_25 / sh_bot40_25)
display "Top1 / Bot40  2026: " %5.2f (sh_top1_26 / sh_bot40_26)
// graficos Lorenz y GIC
// CURVA DE INCIDENCIA DEL CRECIMIENTO (GIC)
summarize ypc_def [aw = w_sem] if anio == 2025
scalar media_2025 = r(mean)
summarize ypc_def [aw = w_sem] if anio == 2026 
scalar media_2026 = r(mean)
local cm = 100 * (media_2026 / media_2025 - 1)

preserve
keep if e30 != 14 & !missing(ypc_def) // excluye salarios nulos y servicio domestico
xtile pc25 = ypc_def [aw = w_sem] if anio == 2025, nq(100)
xtile pc26 = ypc_def [aw = w_sem] if anio == 2026, nq(100)
gen pc = .
replace pc = pc25 if anio == 2025
replace pc = pc26 if anio == 2026
collapse (mean) ypc_def [aw = w_sem], by(anio pc)
reshape wide ypc_def, i(pc) j(anio)
gen gic = 100 * (ypc_def2026 / ypc_def2025 - 1)

twoway (line gic pc, sort), yline(`cm', lpattern(dash)) yline(0) ///
       xtitle("Percentil de ingreso per capita") ///
       ytitle("Crecimiento real 2025-2026 (%)") ///
       title("Curva de incidencia del crecimiento")
graph export "gic_2025_2026.png", replace width(1600)
restore
// LORENZ 2025 y 2026
preserve
keep if e30 != 14 & !missing(ypc_def) & ypc_def >= 0 //Excluye salarios nulos e ingreso domestico
gsort anio ypc_def
by anio: gen w_acum = sum(w_sem)
by anio: gen pob_share = w_acum / w_acum[_N]
gen y_w = ypc_def * w_sem
by anio: gen y_acum = sum(y_w)
by anio: gen lorenz = y_acum / y_acum[_N]

twoway (line lorenz pob_share if anio == 2025, sort) ///
       (line lorenz pob_share if anio == 2026, sort) ///
       (function y = x, range(0 1) lpattern(dash)), ///
       legend(order(1 "2025" 2 "2026" 3 "Igualdad")) ///
       xtitle("Proporcion acumulada de la poblacion") ///
       ytitle("Proporcion acumulada del ingreso") ///
       title("Curva de Lorenz")
graph export "lorenz_2025_2026.png", replace width(1600)
restore
