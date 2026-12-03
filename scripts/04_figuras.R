# ==============================================================================
# 04_figuras.R — Figuras de resultados (CASEN 2022, Ñuble)
# Autora: Camila Bravo Figueroa
# Fecha: 03-12-2026
# Entrada: data/processed/casen_nuble_limpio.dta
# Salida:  output/figuras/fig1_distribucion_ingreso.pdf / .png
#          output/figuras/fig2_ingreso_escolaridad.pdf / .png
# ==============================================================================

library(dplyr)
library(haven)
library(ggplot2)
library(scales)

# -----------------------------------------------------------------------------
# 1. Cargar base procesada y configurar tema y paleta institucional del curso
# -----------------------------------------------------------------------------
casen <- read_dta("data/processed/casen_nuble_limpio.dta") |>
  mutate(
    jefatura = factor(
      jefa_fem,
      levels = c(0, 1),
      labels = c("Jefatura masculina", "Jefatura femenina")
    )
  )

# Paleta institucional del curso (azul UdeC + oro, segura para daltonismo)
colores_jefa <- c(
  "Jefatura masculina" = "#223c6a",
  "Jefatura femenina"  = "#E69F00"
)

# Tema reutilizable con tipografía serif y letra legible
tema_proyecto <- function(base = 14) {
  theme_minimal(base_size = base, base_family = "serif") +
    theme(
      plot.title       = element_text(face = "bold", size = base + 1.5, color = "#223c6a", hjust = 0),
      plot.subtitle    = element_text(color = "grey30", size = base - 2, margin = margin(b = 10)),
      plot.caption     = element_text(color = "grey45", size = base - 4, hjust = 0, margin = margin(t = 10)),
      panel.grid       = element_blank(),
      axis.line.x      = element_line(color = "grey60", linewidth = 0.5),
      legend.position  = "top",
      legend.title     = element_blank()
    )
}

theme_set(tema_proyecto())

mediana_pond <- function(x, w) {
  ok  <- !is.na(x) & !is.na(w)
  ord <- order(x[ok])
  x   <- x[ok][ord]
  w   <- w[ok][ord]
  x[which(cumsum(w) / sum(w) >= 0.5)[1]]
}

dir.create("output/figuras", recursive = TRUE, showWarnings = FALSE)

# -----------------------------------------------------------------------------
# 2. Figura 1: Distribución ponderada del ingreso autónomo por sexo de jefatura
# -----------------------------------------------------------------------------
medianas <- casen |>
  group_by(jefatura) |>
  summarise(med = mediana_pond(yauth, expr), .groups = "drop")

fig1 <- ggplot(casen, aes(x = yauth, fill = jefatura, color = jefatura, weight = expr)) +
  geom_density(alpha = 0.25, linewidth = 1, adjust = 1.2) +
  geom_vline(
    data = medianas,
    aes(xintercept = med, color = jefatura),
    linetype = "dashed", linewidth = 0.9, show.legend = FALSE
  ) +
  annotate(
    "text", x = 522000 - 45000, y = Inf,
    label = "Mediana femenina\n$522.000",
    hjust = 1, vjust = 1.1, size = 4, fontface = "bold",
    family = "serif", color = "#B37700"
  ) +
  annotate(
    "text", x = 634167 + 45000, y = Inf,
    label = "Mediana masculina\n$634.167",
    hjust = 0, vjust = 1.1, size = 4, fontface = "bold",
    family = "serif", color = "#223c6a"
  ) +
  scale_fill_manual(values = colores_jefa) +
  scale_color_manual(values = colores_jefa) +
  scale_x_continuous(
    labels = label_currency(big.mark = ".", decimal.mark = ","),
    breaks = seq(0, 2500000, by = 500000)
  ) +
  scale_y_continuous(labels = NULL, expand = expansion(mult = c(0, 0.18))) +
  coord_cartesian(xlim = c(0, 2500000)) +
  labs(
    title    = "Hogares con jefatura femenina perciben $112.167 menos en su ingreso mediano",
    subtitle = "Distribución ponderada del ingreso autónomo mensual en Ñuble (zoom hasta $2,5 millones)",
    x        = "Ingreso autónomo mensual del hogar ($)",
    y        = "Densidad ponderada",
    caption  = "Fuente: Elaboración propia con datos de CASEN 2022 (MDSF), Ñuble, jefaturas de 20 a 59 años (n = 1.782). Ponderado por expr."
  )

ggsave("output/figuras/fig1_distribucion_ingreso.png", fig1, width = 9.5, height = 5.5, dpi = 300, bg = "white")
ggsave("output/figuras/fig1_distribucion_ingreso.pdf", fig1, width = 9.5, height = 5.5)

# -----------------------------------------------------------------------------
# 3. Figura 2: Ingreso autónomo promedio según escolaridad y sexo de la jefatura
# -----------------------------------------------------------------------------
casen_tramos <- casen |>
  mutate(
    tramo_esc = case_when(
      esc <= 8  ~ "Básica o menos\n(0–8 años)",
      esc <= 12 ~ "Media\n(9–12 años)",
      esc <= 15 ~ "Técnica / Sup. inc.\n(13–15 años)",
      TRUE      ~ "Universitaria o más\n(16+ años)"
    ),
    tramo_esc = factor(
      tramo_esc,
      levels = c(
        "Básica o menos\n(0–8 años)",
        "Media\n(9–12 años)",
        "Técnica / Sup. inc.\n(13–15 años)",
        "Universitaria o más\n(16+ años)"
      )
    )
  ) |>
  group_by(tramo_esc, jefatura) |>
  summarise(
    ingreso_medio = weighted.mean(yauth, expr, na.rm = TRUE),
    .groups = "drop"
  )

fig2 <- ggplot(casen_tramos, aes(x = tramo_esc, y = ingreso_medio, fill = jefatura)) +
  geom_col(position = position_dodge(width = 0.72), width = 0.65, alpha = 0.9) +
  geom_text(
    aes(label = label_currency(big.mark = ".", decimal.mark = ",")(round(ingreso_medio))),
    position = position_dodge(width = 0.72),
    vjust = -0.5, size = 3.6, fontface = "bold", family = "serif", color = "grey20"
  ) +
  scale_fill_manual(values = colores_jefa) +
  scale_y_continuous(
    labels = label_currency(big.mark = ".", decimal.mark = ","),
    expand = expansion(mult = c(0, 0.14))
  ) +
  labs(
    title    = "La brecha de ingreso autónomo persiste en todos los niveles de escolaridad",
    subtitle = "Ingreso autónomo mensual promedio ponderado del hogar según escolaridad y sexo de la jefatura en Ñuble",
    x        = "Nivel de escolaridad de la jefatura de hogar",
    y        = "Ingreso autónomo mensual promedio ($)",
    caption  = "Fuente: Elaboración propia con datos de CASEN 2022 (MDSF), Ñuble, jefaturas de 20 a 59 años (n = 1.782). Ponderado por expr."
  )

ggsave("output/figuras/fig2_ingreso_escolaridad.png", fig2, width = 9.5, height = 5.5, dpi = 300, bg = "white")
ggsave("output/figuras/fig2_ingreso_escolaridad.pdf", fig2, width = 9.5, height = 5.5)
