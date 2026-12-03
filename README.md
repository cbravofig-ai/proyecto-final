# Ingreso autónomo de los hogares según el sexo de la jefatura de hogar en Ñuble (CASEN 2022)
 
Proyecto final - Entrega final (Hito 4)  
Autora: Camila Bravo Figueroa  
Fecha: 03-12-2026  
Profesor: Ariel Soto Caro
 
> **Estado:** Entrega final. El repositorio contiene la limpieza, las estadísticas
descriptivas ponderadas, los modelos, las figuras, el informe en LaTeX y la
presentación en Quarto. Todo se reproduce desde los datos crudos ejecutando los
scripts en orden.
 
## Pregunta
 
¿Cuánto menor es el ingreso autónomo mensual de los hogares con jefatura femenina
respecto de los hogares con jefatura masculina en la Región de Ñuble, entre jefaturas
de 20 a 59 años, a igual escolaridad, edad de la jefatura y tamaño del hogar?
 
**Por qué importa:**  
Permite observar si los hogares con jefatura femenina tienen menos ingresos aun
con igual escolaridad y tamaño que los hogares con jefatura masculina. Además,
aporta evidencia para el diseño de políticas públicas en materia de brechas de
género y permite conocer cuánto es esta diferencia en pesos.
 
## Resultado principal
 
A igual escolaridad, edad y tamaño del hogar, la jefatura femenina se asocia a un
ingreso autónomo mensual **24,0 % menor** (β = −0,275; p < 0,001), equivalente a
**−$152.471 al mes** evaluado en la mediana masculina ($634.167). La asociación se
mantiene al incluir los hogares con ingreso cero mediante `asinh`. Es una
asociación, no un efecto causal.
 
## Datos
 
| | |
|---|---|
| **Fuente** | Encuesta CASEN 2022, Ministerio de Desarrollo Social y Familia |
| **Enlace** | https://observatorio.ministeriodesarrollosocial.gob.cl/encuesta-casen-2022 |
| **Fecha de descarga** | 12-11-2026 |
| **Archivos en `data/raw/`** | `casen_2022.RData` (base), `Libro_de_codigos_Casen_2022.xlsx`, `Nota_uso_base_de_datos_Casen_2022.pdf`. No se editan. |
| **Unidad de observación** | Personas en la base original; al filtrar la jefatura de hogar (`pco1 == 1`) queda un hogar por registro |
| **Cobertura** | Región de Ñuble (`region == 16`), jefaturas de 20 a 59 años. |
| **Variables** | `yauth` (ingreso autónomo del hogar), `sexo`, `edad`, `pco1`, `esc` (escolaridad), `tot_per_h` (personas en el hogar), `expr` (factor de expansión regional) |
| **Casos** | 1.791 hogares iniciales (834 con jefatura masculina, 957 con femenina); 9 sin dato de `esc`. Tras la limpieza quedan 1.782 hogares (829 con jefatura masculina, 953 con femenina): 1.671 con `yauth > 0` y 111 con `yauth = 0` |
 
Los números iniciales salen de `scripts/00_exploracion.R` y la muestra final documentada de `scripts/01_limpiar.R`.
 
## Limpieza
 
- **Faltantes:** se excluyen 9 hogares sin dato de escolaridad (0,5 % de la muestra), en lugar de imputarlos, porque `esc` es una variable clave del modelo.
- **Ingreso cero:** 111 hogares registran `yauth = 0`. No son errores de registro, sino hogares sin ingreso autónomo. Como ln(0) no existe, quedan fuera del modelo en logaritmo (n = 1.671) y se conservan en la especificación con `asinh` (n = 1.782).
- **Valores extremos:** los ingresos altos (percentil 99 de $4.525.000; máximo de $9.643.334) se mantienen porque corresponden a hogares reales; el uso de ln y asinh reduce su influencia.
 
## Modelo estimado
 
```math
\ln(\text{yauth}) = \beta_0 + \beta_1(\text{jefa\_fem}) + \beta_2(\text{esc}) + \beta_3(\text{edad}) + \beta_4(\text{tot\_per\_h}) + u
```
 
Estimado por MCO con ponderador `expr` (`[pw=expr]`, con errores estándar robustos)
en `scripts/03_modelar.do`. Como $\ln(0)$ no existe, se estiman dos versiones:
`ln(yauth)` sin los hogares con ingreso cero (modelo bruto y modelo con controles),
y `asinh(yauth)` con todos los hogares como chequeo de robustez. Los resultados se
interpretan como asociaciones y la magnitud se expresa en pesos en el informe y en
la presentación.
 
## Estructura del repositorio
 
```text
proyecto-final/
├── data/
│   ├── raw/                  datos originales sin editar (CASEN 2022)
│   └── processed/
│       └── casen_nuble_limpio.dta
├── scripts/
│   ├── 00_exploracion.R      carga, filtra y verifica la base (Hito 1)
│   ├── 01_limpiar.R          limpia, documenta NA/outliers y exporta a .dta
│   ├── 02_describir.R        estadísticas descriptivas ponderadas y Tabla 1
│   ├── 03_modelar.do         modelos MCO ponderados (macros, loop y esttab)
│   └── 04_figuras.R          figuras de resultados con ggplot2
├── output/
│   ├── 03_modelar.log        bitácora de ejecución de Stata
│   ├── figuras/
│   │   ├── fig1_distribucion_ingreso.png / .pdf
│   │   └── fig2_ingreso_escolaridad.png / .pdf
│   └── tablas/
│       ├── tabla1_descriptivos_casen.csv / .tex / .png
│       └── modelos_hito2.tex / .rtf
├── estilo/                   tema visual de la presentación
│   ├── estilo.scss           paleta azul y oro de las figuras
│   ├── fuentes.html          declara la tipografía del informe
│   └── fuentes/              Latin Modern Roman (licencia GUST, libre)
├── readings/                 literatura de apoyo
├── informe.tex               informe en LaTeX
├── informe.pdf               informe compilado
├── presentacion.qmd          presentación en Quarto
├── presentacion.html         presentación renderizada (autocontenida)
└── README.md
```
 
## Uso de R y Stata
 
- **R** para limpiar y describir: la base viene en formato `.RData`, que Stata no
lee, así que limpiarla en R evita una conversión previa. Los datos pasan a Stata
como archivo `.dta` (`haven::write_dta()`), y las estadísticas descriptivas
ponderadas se generan con `dplyr` y `tinytable`.
- **Stata** para estimar: `regress` con ponderadores `[pw=expr]` y `esttab`, que
deja la tabla lista para incluirla en el informe LaTeX. Las especificaciones con
controles se recorren con un loop `foreach`.
- **R** para comunicar: figuras con `ggplot2` (`04_figuras.R`) y presentación con
Quarto. En la presentación, la tabla de resultados se genera con `lm()` ponderado
y errores robustos HC1 (`sandwich`), que reproducen exactamente los coeficientes y
errores estándar de Stata.
 
## Cómo reproducir
 
1. Abrir `proyecto-final.Rproj` en RStudio.
2. Tener instalados los paquetes de R: `dplyr`, `tidyr`, `haven`, `broom`, `tinytable`, `ggplot2`, `scales`, `knitr` y `sandwich`.
3. Ejecutar en orden `scripts/01_limpiar.R` y `scripts/02_describir.R`.
4. Abrir Stata, ubicarse en la raíz del proyecto con `cd "ruta/a/proyecto-final"` y ejecutar `do scripts/03_modelar.do` (el script instala `estout` automáticamente si no está disponible).
5. Volver a RStudio y ejecutar `scripts/04_figuras.R`.
6. Compilar `informe.tex` con LaTeX (pdfLaTeX); incluye las figuras y tablas de `output/` con `\includegraphics` e `\input`.
7. Abrir `presentacion.qmd` en RStudio y presionar **Render** (requiere Quarto). Genera `presentacion.html`.
 
## Declaración de autoría humana y uso de tecnologías digitales emergentes
 
## Declaración de autoría humana y uso de tecnologías digitales emergentes

- **Integrantes y responsabilidades:** Camila Bravo Figueroa (trabajo individual: 
pregunta, datos, código, análisis y redacción).
- **Herramienta(s) de IA utilizada(s):** Gemini y Claude.
- **Para qué se usó:**
  - **Gemini:** En el Hito 1, como apoyo para ubicar informes chilenos relacionados 
  con la pregunta y resolver errores de carga del archivo `.RData` en `00_exploracion.R`. 
  En el Hito 2, como consulta puntual para resolver dudas de sintaxis en R y Stata 
  (`tinytable`, `estadd` y `esttab`), verificar que el flujo cumpliera con la pauta 
  de reproducibilidad y ajustar el formato de las tablas y mensajes de commit. En el 
  Hito 3 y Hito 4, para depurar errores de compilación en LaTeX (`babel` y formato 
  APA 7 en `informe.tex`), estructurar la presentación en Quarto (`presentacion.qmd`) 
  y revisar la lista de verificación final.
  - **Claude:** Como apoyo para desarrollar y refinar la estética visual de las 
  láminas de la presentación en Quarto (hoja de estilos `estilo/estilo.scss`, 
  tipografía y armonía cromática con las figuras).
- **Qué hice yo:** Planteé la pregunta de investigación, la justificación y el 
diseño empírico; revisé el libro de códigos y la literatura; definí y justifiqué 
todas las decisiones de limpieza (faltantes, ceros y outliers); construí, adapté 
y ejecuté personalmente en RStudio, Stata y Overleaf todos los scripts (`00` a `04`), 
el informe y la presentación; verifiqué cada salida numérica, figura y tabla generada; 
y gestioné el control de versiones en GitHub.
- **Verificación:** Confirmo que entiendo y puedo explicar todo lo que entrego, 
incluida cada línea de código.
