# Carte de l'indice moyen de la saison par zone pour le README (figures/indice_moyen.png). Lancer depuis la racine du projet.

library(ggplot2)
update_geom_defaults("text", list(family = "Arial"))
source("R/donnees.R")

# Flèche du nord fine et échelle en simple trait, en gris (carte en longitude/latitude)
echelle_nord <- function(emprise, km) {
  larg <- emprise[["xmax"]] - emprise[["xmin"]]
  haut <- emprise[["ymax"]] - emprise[["ymin"]]
  dx <- km / (111.32 * cos(mean(c(emprise[["ymin"]], emprise[["ymax"]])) * pi / 180)) # km convertis en degrés de longitude
  x0 <- emprise[["xmin"]] + larg * 0.04
  y0 <- emprise[["ymin"]] + haut * 0.04
  xn <- emprise[["xmax"]] - larg * 0.05
  yn <- emprise[["ymax"]] - haut * 0.12
  list(
    annotate("segment", x = x0, xend = x0 + dx, y = y0, yend = y0, colour = "grey35", linewidth = 0.4),
    annotate("segment", x = c(x0, x0 + dx), xend = c(x0, x0 + dx), y = y0, yend = y0 + haut * 0.012, colour = "grey35", linewidth = 0.4),
    annotate("text", x = x0 + dx / 2, y = y0 + haut * 0.03, label = paste(km, "km"), size = 3, colour = "grey35"),
    annotate("segment", x = xn, xend = xn, y = yn, yend = yn + haut * 0.06, colour = "grey35", linewidth = 0.4, arrow = arrow(length = unit(1.8, "mm"), type = "closed")),
    annotate("text", x = xn, y = yn + haut * 0.085, label = "N", size = 3.2, colour = "grey35")
  )
}

A <- charger(".")
zones <- A$zones
zones$indice <- colMeans(A$S)
emprise <- sf::st_bbox(zones)
emprise[c("xmin", "ymin")] <- emprise[c("xmin", "ymin")] - c(0.035, 0.008)
emprise[c("xmax", "ymax")] <- emprise[c("xmax", "ymax")] + c(0.012, 0.012)
cote <- sf::st_crop(sf::st_geometry(sf::st_read("data/processed/osm_cote.geojson", quiet = TRUE)), emprise)

# Cinq classes à bornes rondes, mêmes teintes que l'atlas en ligne
bornes <- c(-Inf, 55, 60, 65, 70, Inf)
zones$classe <- cut(zones$indice, bornes, labels = c("moins de 55", "55 à 60", "60 à 65", "65 à 70", "70 ou plus"))
couleurs <- c("#e3f1d8", "#9fd3b8", "#4fa8b8", "#2f6f9f", "#3b2a6e")

# Titre qui donne le résultat : écart entre les zones tournées vers l'ouest (côte sauvage) et toutes les autres
ouest <- zones$facing %in% c("ouest", "sud-ouest", "nord-ouest")
ecart <- round(mean(zones$indice[ouest]) - mean(zones$indice[!ouest]))
titre <- sprintf("La côte sauvage devance le reste de la presqu'île de %d points en moyenne", ecart)
meilleure <- zones[which.max(zones$indice), ]

ggplot() +
  geom_sf(data = cote, colour = "grey55", linewidth = 0.3) +
  geom_sf(data = zones, aes(fill = classe), colour = "white", linewidth = 0.15) +
  scale_fill_manual(values = couleurs, name = "Indice moyen (0 à 100)", drop = FALSE) +
  guides(fill = guide_legend(nrow = 1, title.position = "top", label.position = "bottom", keywidth = unit(12, "mm"), keyheight = unit(3, "mm"))) +
  annotate("text", x = emprise[["xmin"]] + 0.004, y = mean(emprise[c("ymin", "ymax")]), label = "Côte sauvage", fontface = "italic", size = 3.4, colour = "grey40", hjust = 0) +
  annotate("text", x = emprise[["xmax"]] - 0.004, y = emprise[["ymax"]] - 0.012, label = "Baie de\nQuiberon", fontface = "italic", size = 3.4, colour = "grey40", hjust = 1) +
  echelle_nord(emprise, 2) +
  coord_sf(xlim = emprise[c("xmin", "xmax")], ylim = emprise[c("ymin", "ymax")], expand = FALSE) +
  labs(
    title = titre,
    subtitle = sprintf("Pêche au bar à Quiberon : indice moyen de chaque zone, toutes heures du 21 juin au 21 septembre %s.\nMeilleure zone : %s, face %s (%d).", A$meta$year, meilleure$name, meilleure$facing, round(meilleure$indice)),
    caption = "Météo rejouée de 2000 à la dernière saison terminée (ERA5, Copernicus Marine). Côte : © les contributeurs d'OpenStreetMap (ODbL)."
  ) +
  theme_void(base_family = "Arial") +
  theme(
    plot.title = element_text(face = "bold", size = 12.5, margin = margin(b = 4)),
    plot.subtitle = element_text(colour = "grey35", size = 9.5, margin = margin(b = 8)),
    plot.caption = element_text(colour = "grey45", size = 8, hjust = 0),
    plot.title.position = "plot",
    plot.caption.position = "plot",
    legend.position = "bottom",
    legend.justification = "left",
    legend.title = element_text(size = 9, colour = "grey25"),
    legend.text = element_text(size = 8, colour = "grey25"),
    plot.background = element_rect(fill = "white", colour = NA),
    plot.margin = margin(10, 12, 8, 10)
  )
ggsave("figures/indice_moyen.png", width = 7.5, height = 7.6, dpi = 200, bg = "white")
