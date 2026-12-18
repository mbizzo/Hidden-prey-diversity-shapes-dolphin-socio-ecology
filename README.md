# Environmental DNA reveals individual specialisation, social assortment, and site fidelity across a marine heatwave in dolphins

Data and analysis code for Bizzozzero et al., *Environmental DNA reveals individual specialisation, social assortment, and site fidelity across a marine heatwave in dolphins*, and its Supplementary Information (SI).

## Repository structure

```
data/        input data: compiled survey data set, prey field coverage tables, maps, stable isotope results
             (descriptions in data/README_input_data.md)
scripts/     analysis scripts, numbered in the order in which they are run
renders/     HTML renders of the scripts (code, output and figures), named as the scripts
output/      created by the scripts: figures, tables and intermediate files, one folder per script
models/      fitted Bayesian models of the social analyses (not included, see below)
```

All scripts are run with `scripts/` as the working directory (e.g. open an `.Rmd` in RStudio and knit it; the HTML is written to `renders/`). All paths are relative to `scripts/`. All analyses use the prey field maps thresholded at an assignment probability of 0.4 (`TH = 0.4` at the top of each script).

## Run order

```
data/ (compiled data set, coverage tables, maps)
        │
(1) 1_ForagingNicheFidelity.Rmd
        │  writes to output/1_ForagingNicheFidelity/:
        │  compiled_dataTH0.4_obs_min10_98_allgrp_newPerm.csv,
        │  compiled_data_Foraging_TH0.4_obs_min10_98_allgrp_newPerm.csv,
        │  psi_pw_ea_TH0.4_obs_min10_98_allgrp.csv, psi_pw_we_TH0.4_obs_min10_98_allgrp.csv
        ├──► (2) 2_SpecIndexStats.Rmd
        ├──► (3) 3_BorderAlignment_ShiftTest.Rmd
        ├──► (5) 5_NicheOverlapSociality.Rmd
        └──► (7) 7a_IsotopeDataImport.R, then 7b_StableIsotopeAnalysis.Rmd
(4) 4_PreyFieldStability.R   (needs only data/)
```

| Step | Script | Input | Render |
|---|---|---|---|
| 1 | `1_ForagingNicheFidelity.Rmd` | compiled data set, coverage tables, prey field maps, effort rasters, environmental layers | `1_ForagingNicheFidelity.html` |
| 2 | `2_SpecIndexStats.Rmd` | output of step 1 | `2_SpecIndexStats.html` |
| 3 | `3_BorderAlignment_ShiftTest.Rmd` | output of step 1, prey field maps, KDE90 | `3_BorderAlignment_ShiftTest.html` |
| 4 | `4_PreyFieldStability.R` | compiled data set, coverage tables, prey field maps, KDE90 | R script without HTML; its table: `4_PreyFieldStability_TableS_PreyField_change_KDE90_TH0.4.csv` |
| 5 | `5_NicheOverlapSociality.Rmd` | output of step 1, maps, fitted models | `5_NicheOverlapSociality.html` |
| 7 | `7a_IsotopeDataImport.R`, then `7b_StableIsotopeAnalysis.Rmd` | stable isotope results, compiled data set, output of step 1 | `7_StableIsotopeAnalysis.html` |

Steps 2 to 5 and 7 are independent of each other and can be run in any order once step 1 has run.

**Run times.** Step 1 runs the Monte Carlo randomisation of the population specialisation index (9,999 draws) and takes several hours. At the end it saves its workspace to `output/1_ForagingNicheFidelity/WS04.RData`; when this file exists, it is loaded in the setup chunk and the randomisation is not repeated (about 50 min). Step 3 saves its null placements and reuses them when they exist.

**Fitted models.** The Bayesian models of step 5 are loaded from `models/`; the `brm()` call that fitted each model is given, commented out, directly above its `load()`. The fitted models (about 3 GB) are too large for this repository. They are available from the authors on request and go into `models/sociality/` (section 4.4) and `models/sociality_HRO/` (sections 4.5–4.7).

**Software.** R 4.3.0 with the packages adehabitatHR, asnipe, brms (backend cmdstanr), changepoint.np, cowplot, dendextend, dplyr, GGally, gghalves, ggnewscale, ggplot2, ggraph, ggspatial, gridExtra, igraph, magick, patchwork, plyr, purrr, raster, reshape2, sf, SIBER, sp, terra, tidygraph, tidyr and tidyverse.

## Which script produces which part of the paper

Output files are in `output/<script>/` with the threshold in their name.

### Main text

| Item | Content | Script, section | Output file |
|---|---|---|---|
| Results: S_I, S_P | individual and population specialisation, Monte Carlo null model | 1, sections 3, 4, 6 | HTML |
| Fig. 2 | S_I by sex and subpopulation | 2, section 1.2 | `SI_stats_effectplot_0.4.png` |
| Results: border test | spatially explicit null model | 3 | `Border_shift_summary_TH0.4.csv` |
| Results: prey field change | share of foraging locations in the KDE90 whose prey field changed | 4 | `TableS_PreyField_change_KDE90_TH0.4.csv` |
| Fig. 3 | predominant prey field per reference period, fidelity compared with a permutation null, prey field change model | 1, sections 9.4–9.6 | `Fig3_stability_combined_0.4.png/.pdf` |
| Fig. 4 | δ¹⁵N by prey field | 7b, section 5 | `N_complete_plot_period_0.4.tiff` |
| Table 1 | social models: PS_I, foraging home range overlap (HRO) and social association (SRI) | 5, sections 4.4–4.7 | `Table1_social_models_TH0.4.csv` |
| Fig. 5 | social networks on the prey field map | 5, section 3.1 | `map_net_sh_0.4.png` |

### Supplementary Information

| Item | Content | Script, section | Output file |
|---|---|---|---|
| Fig. S3 | individuals included in the S_I analysis | 1, section 2 | `SI_ind_overview_plot_0.4.png` |
| Fig. S4 | Monte Carlo null model of S_P | 1, section 6 | `SI_permutation_combined_0.4.png` |
| Fig. S5 | foraging proportions per individual | 1, section 7.4 | `perc_Ind_plot_0.4.png` |
| Section S1, Fig. S6, Table S1 | border test | 3, sections 3–4 | `Fig_Border_alignment_0.4.png/.pdf`, `Border_shift_summary_TH0.4.csv` |
| Section S2, Table S2 | S_I and age | 2, age model | HTML |
| Table S3 | fidelity per pair of reference periods | 1, section 9.4 | HTML |
| Section S3, Table S4 | S_I before and after the 2011 marine heatwave | 2, section 1.3 | `SI_before_after_heatwave_TH0.4.csv` |
| Fig. S7 | stable isotope samples | 7b, section 3 | `Sample_overview2_period_0.4.tiff` |
| Section S4, Table S5 | δ¹⁵N and δ¹³C over time | 7b, section 4 | HTML |
| Section S5, Table S6, Fig. S8 | δ¹³C by prey field | 7b, section 6 | `niche_plot_C_period_0.4.tiff` |
| Fig. S9 | social networks | 5, section 3.2 | `soc_net_sh_0.4.png` |
| Fig. S10 | hierarchical clustering of the social networks | 5, section 5 | `dendrograms_all_0.4.png` |

The maps of the study area and prey fields (Fig. 1; SI Figs. S1, S2, S12) and the survey effort figure (SI Fig. S11) were made when the data set was compiled (see below).

## Data

The compiled data set (`data/compiled_data_TH0.4_98.csv`) was extracted from the long-term database of the Shark Bay Dolphin Research Project and joined with the prey field maps and the survey effort maps. Access to the database is restricted; the extraction code is therefore not included. The names of the dolphins are replaced by codes (`ANON####`), the same code for the same individual in all files. The key is not part of this repository; it is available from the authors on request. The renders were made with the original names; the names were replaced by the codes afterwards and the figures showing names were redrawn with the coded data. `data/README_input_data.md` describes every column of the input tables and lists the maps and the stable isotope data.
