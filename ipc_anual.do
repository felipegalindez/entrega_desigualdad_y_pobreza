//  programa:	ipc_anual.do
//  fuente:		INE, Estadísticas económicas > Precios > IPC > Series históricas,
//				"Total del País, índice general y variación mensual, acumulada del
//				año, últimos doce meses, trimestre, cuatrimestre y semestre, base
//				Octubre 2022=100 (07/1937-)":
//				https://www5.ine.gub.uy/documents/Estadísticaseconómicas/SERIES Y OTROS/IPC/Base Octubre 2022=100/IPC gral y variaciones_base 2022.xlsx

clear all

* carpeta donde está el archivo del INE; ahí mismo queda ipc_anual.dta
cd "C:\Users\ASUS\Desktop\FCEA\desigualdad_y_pobreza\Stata\entrega_final"

* el archivo tiene diez filas de título, la fecha en la columna A (formato
* mes-año de Excel) y el índice en la B desde la fila 11; al final una fila
* vacía y la fuente. Importamos solo el bloque de datos (si bajan una versión
* más nueva, tiene más filas: ajustar la última fila del rango)
import excel using "IPC gral y variaciones_base 2022.xlsx", cellrange(A11:B1081) clear
describe							// A es fecha (Stata reconoce el formato de Excel), B es número
list in 1/3
list in -3/-1

rename A fecha
rename B ipc
gen anio = year(fecha)
gen mes  = month(fecha)


keep if inrange(anio, 1997,2026)
* numerador del deflactor: el IPC de diciembre de 2025, el mismo mes al que
* llevamos la ECH en el Taller 3
summarize ipc if anio == 2026 & mes == 6, meanonly
scalar ipc_base = r(mean)

* deflactor: cada ingreso anual se lleva a pesos de diciembre de 2025
*	deflct = IPC dic-2025 / IPC promedio del año
gen deflct = ipc_base / ipc

label variable ipc    "IPC general mensual base oct-2022 = 100"
label variable deflct "Deflactor mensual a pesos de junio de 2026"

keep anio mes fecha ipc deflct
sort anio mes

save "ipc_anual_hasta_2026.dta", replace

exit
