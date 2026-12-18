# Analyses for Bizzozzero et al., "Environmental DNA reveals individual specialisation, social assortment, and site fidelity across a marine heatwave in dolphins".
# Run from the scripts/ folder of the repository (working directory = scripts/).
#
# Prey field stability per gulf: share of 500 m cells within the core study areas (KDE90, as in Fig. 1)
# that change prey field between consecutive reference periods,
# overall and weighted by foraging surveys in the earlier period, plus clumping of changed cells.
# Threshold of the prey field maps: TH = 0.4.
# The output table is reported in the Results and shown in Fig. S2 (prey field change at foraging locations).

out_dir <- "../output/4_PreyFieldStability/"; dir.create(out_dir, recursive = TRUE, showWarnings = FALSE)
suppressMessages({library(dplyr); library(tidyr); library(terra); library(sf)})
options(dplyr.summarise.inform = FALSE, width = 200)
TH <- 0.4
ref_years <- c(2002, 2010, 2014, 2016, 2021)

# Prey field maps per reference period
maps <- rast(c(file.path("../data/maps/prey_fields_2002_2016", paste0("predicted_clusters_ge_", ref_years[1:4], ".tif")),
               "../data/maps/prey_fields_2021/predicted_clusters_ge.tiff"))
names(maps) <- ref_years
# Assignment probabilities; cells with MaxProb < TH are unassigned (as in Fig. 1)
maxprob <- rast(c(file.path("../data/maps/prey_fields_2002_2016", paste0("MaxProb_ge_", ref_years[1:4], ".tiff")),
                  "../data/maps/prey_fields_2021/MaxProb_ge.tiff"))
zv <- values(maps)
zv[values(maxprob) < TH] <- NA

# Core study areas (KDE90 of all surveys), project 1 = eastern gulf, 2 = western gulf
kde <- list(`1` = st_read("../data/maps/kde90/kde_90_Ea_98/kde_90_Ea_98.shp", quiet = TRUE),
            `2` = st_read("../data/maps/kde90/kde_90_We_98/kde_90_We_98.shp", quiet = TRUE))
kde <- lapply(kde, function(p) st_transform(p, crs(maps)))
# cells whose centre lies within the KDE90 polygon (as for the coverages of Fig. 1)
kde_cells <- lapply(kde, function(p) which(!is.na(values(rasterize(vect(p), maps[[1]])))))
sapply(kde_cells, length)

# Check: prey field composition within KDE90 should reproduce the coverage files (Fig. 1B)
coverage_check <- bind_rows(lapply(names(kde_cells), function(g) {
  sc <- kde_cells[[g]]
  bind_rows(lapply(as.character(ref_years), function(y) {
    z <- zv[sc, y]; z <- z[!is.na(z)]
    tibble(project = as.integer(g), Year = as.integer(y), Cluster = 1:5, pct_here = 100 * tabulate(z, 5) / length(z))
  }))
}))
cov_files <- bind_rows(read.csv(paste0("../data/coverage_results_Ea_98", TH, ".csv")) %>% mutate(project = 1L),
                       read.csv(paste0("../data/coverage_results_We_98", TH, ".csv")) %>% mutate(project = 2L))
coverage_check <- coverage_check %>% left_join(cov_files, by = c("project", "Year", "Cluster")) %>%
  mutate(Percentage = coalesce(Percentage, 0), diff = round(pct_here - Percentage, 2))
cat("Max. absolute difference to coverage files (percentage points):", max(abs(coverage_check$diff)), "\n")

# Foraging surveys (one per individual per day, as for S_I) for the use weighting
data <- read.csv(paste0("../data/compiled_data_TH", TH, "_98.csv"))
data$cell <- cellFromXY(maps, as.matrix(data[, c("longitude", "latitude")]))
forage <- data %>%
  filter(activityPrimaryText == "Forage", is_calf == "no", !is.na(cell), !is.na(biotic_zone)) %>%
  group_by(Date, ID_project) %>% slice(1) %>% ungroup()

pairs <- list(c(2002, 2010), c(2010, 2014), c(2014, 2016), c(2016, 2021))
stability <- bind_rows(lapply(names(kde_cells), function(g) {
  sc <- kde_cells[[g]]
  bind_rows(lapply(pairs, function(p) {
    a <- as.character(p[1]); b <- as.character(p[2])
    ok <- !is.na(zv[sc, a]) & !is.na(zv[sc, b])          # cells mapped in both periods
    s2 <- sc[ok]; ch <- zv[s2, a] != zv[s2, b]
    use <- forage %>% filter(project == as.integer(g), Ref_Year == p[1]) %>% count(cell)
    w <- use$n[match(s2, use$cell)]; w[is.na(w)] <- 0
    # clumping of changed cells (share whose 8 neighbours are mostly changed; share in patches >= 10 cells)
    chr <- rast(maps[[1]]); values(chr) <- NA; chr[s2] <- as.integer(ch)
    nb <- focal(chr, w = matrix(c(1, 1, 1, 1, 0, 1, 1, 1, 1), 3), fun = "mean", na.rm = TRUE)
    psz <- table(values(patches(classify(chr, cbind(0, NA)), directions = 8)))
    tibble(project = as.integer(g), pair = paste0(a, "->", b), cells = length(s2),
           changed_all = mean(ch),
           changed_weighted_by_foraging = if (sum(w) > 0) sum(w * ch) / sum(w) else NA_real_,
           changed_used_cells = if (any(w > 0)) mean(ch[w > 0]) else NA_real_,
           changed_unused_cells = mean(ch[w == 0]),
           foraging_surveys = sum(w),
           clumped_share = mean(values(nb)[s2][ch] >= 0.5, na.rm = TRUE),
           share_in_patches_ge10 = sum(psz[psz >= 10]) / sum(psz))
  }))
}))
stability %>% mutate(gulf = ifelse(project == 1, "EG", "WG"), across(where(is.double), ~ round(.x, 3))) %>% print()
write.csv(stability, paste0(out_dir, "TableS_PreyField_change_KDE90_TH", TH, ".csv"), row.names = FALSE)
