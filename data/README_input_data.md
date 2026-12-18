# Input data

The compiled data set `compiled_data_TH0.4_98.csv` is the input of all analyses. It was extracted from the Shark Bay Dolphin Research Project database and joined with the prey field maps (assignment probability threshold 0.4) and the survey effort maps.

## `compiled_data_TH0.4_98.csv`

One row per individual dolphin per survey (73,593 rows; 21,064 surveys; 2,639 individuals). Built from the project database (tables `tbl_survey`, `tbl_waypoint`, `link_survey_individual`, `link_survey_foragetype`, `code_activity`, `code_foragetype`, `tbl_individual`, `link_maternity`, consortship tables) and the prey field and effort maps.

**Which surveys are included.** Surveys from 1998 to 2024; resights excluded (`isResight = 0`); only individuals present in the first five minutes of the survey; surveys with a GPS outlier removed; only surveys whose start location lies inside the core study area of either gulf (90% kernel density estimate of all survey locations 1998–2024, KDE90). Coordinates are UTM zone 49 S (GRS80, metres). Missing values are `NA`.

### Survey information (from the database)

| Column | Description |
|---|---|
| `project` | Study site: 1 = eastern gulf, 2 = western gulf |
| `id` | Survey ID (unique per survey) |
| `Date` | Survey date (YYYY-MM-DD), from the start waypoint |
| `year` | Calendar year of the survey |
| `isResight` | Resight of a group already surveyed that day (always 0 here; resights excluded) |
| `activityPrimary` | Code of the predominant group activity: 0 = unknown, 1 = rest, 2 = travel, 3 = socialise, 4 = forage |
| `activityPrimaryText` | Text of `activityPrimary` (`Unknown`, `Rest`, `Travel`, `Socialize`, `Forage`) |
| `numberDolphinsIN5number` | Number of dolphins in the group in the first five minutes |
| `numberDolphinsIN5estimate` | Whether that number is an estimate (−1 = yes, 0 = no; database boolean) |
| `Group_FT` | Foraging type(s) recorded for the group in this survey; several types are given as a comma-separated list; `NA` if none recorded |
| `longitude`, `latitude` | Start location of the survey, UTM easting and northing (m), despite the column names |

### Individual information (from the database)

| Column | Description |
|---|---|
| `id_individual` | Individual code (`ANON####`, replaces the name used in the database; the key is available from the authors on request). Unidentified individuals keep their two-letter code from the database with the survey-specific number in front (e.g. `1AF`): second letter = age class or calf (A adult, J juvenile, C calf), third = sex (F, M, X unknown) |
| `ID_project` | Unique individual ID: `id_individual` + `_` + `project` (some codes are used in both gulfs) |
| `survey_ind_id` | Unique record ID: survey `id` + `_` + `id_individual` |
| `Ind_FT` | Foraging type recorded for this individual in this survey (e.g. `sponging`), `NA` if none |
| `sex` | `female`, `male` or `unknown`; from genetics, sex-specific behaviour or presence of a dependent calf; when the sources disagree, female is taken (these individuals all had several calves). Unidentified individuals get the sex in their code (AF, JF, CF = female; AM, JM, CM = male) |
| `birthdate` | Estimated birth date. In the western gulf set to `NA` when the estimate is uncertain by more than 3 years (1,096 days) |
| `age` | Age at the survey in years (rounded; from `Date` − `birthdate`; three negative estimates set to 0) |
| `is_sponger` | `yes` if the individual was recorded sponging (`Ind_FT = sponging`) in at least two surveys (identified individuals only), else `no` |
| `is_calf` | `yes` if the individual was a calf in this survey (age < 4 years, or an unidentified calf code `nC?`) |
| `is_mother` | `yes` if the individual's calf (from the maternity table) was in the same survey; unidentified females (`nAF`, `nJF`) are marked as mothers when an unidentified calf with the same number was present |

### Group information (derived per survey)

| Column | Description |
|---|---|
| `grp_comp` | Sex composition of the adults (age ≥ 4 or unknown age, calves excluded): `females` (all known females), `males` (all known males), `mixed` (at least one known female and one known male), `unknown` (an otherwise single-sex group with one or more adults of unknown sex) |
| `calf_pres` | `yes` if a calf was present in the survey |
| `calves_count` | Number of calves in the survey |
| `indep_numberDolphinsIN5` | `numberDolphinsIN5number` − `calves_count` (independent individuals) |
| `cons_pres` | `yes` if a confirmed consortship (female or male score "yes" or "resight") was recorded in the survey; systematically recorded only from 2015, so `NA` before 2015 |
| `ind_cons_score` | Consortship score of this individual in this survey (`yes`, `resight`, `probable`, `maybe`, `no`); `no` if not in a confirmed consortship; `NA` before 2015 |

### Spatial information (from the maps)

| Column | Description |
|---|---|
| `raster_cell_id` | ID of the 500 m × 500 m grid cell of the survey location |
| `survey_count` | Number of surveys (all activities, no resights) in that grid cell in that year (yearly effort rasters) |
| `Ref_Year` | Reference period (prey field map) assigned to the survey: the map year closest to the survey year (2002, 2010, 2014, 2016 or 2021; on a tie the earlier map) |
| `biotic_zone` | Prey field at the survey location in the map of `Ref_Year`: 1–5 = prey fields A–E. `NA` if the assignment probability of the cell is below 0.4 |
| `YCP` | Key `Ref_Year`\_`biotic_zone`\_`project`, used to join `Percentage` |
| `Percentage` | Share (%) of the mapped core study area (KDE90, cells with assignment probability ≥ 0.4) of that gulf covered by this prey field in `Ref_Year` (from the coverage tables) |

## Coverage tables `coverage_results_Ea_980.4.csv` (eastern gulf) and `coverage_results_We_980.4.csv` (western gulf)

| Column | Description |
|---|---|
| `Year` | Reference period (map year) |
| `Cluster` | Prey field (1–5 = A–E) |
| `Percentage` | Share (%) of the mapped cells inside the KDE90 of the gulf (assignment probability ≥ 0.4) belonging to this prey field |

## Maps (`maps/`)

All rasters have a resolution of 500 m × 500 m and are in UTM zone 49 S (GRS80, metres).

| Folder / file | Content |
|---|---|
| `prey_fields_2002_2016/predicted_clusters_ge_<year>.tif` | Prey field (1–5 = A–E) of each cell in the reference periods 2002, 2010, 2014 and 2016 |
| `prey_fields_2002_2016/MaxProb_ge_<year>.tiff` | Assignment probability of the prey field of each cell; cells below 0.4 are left unassigned |
| `prey_fields_2021/predicted_clusters_ge.tiff`, `MaxProb_ge.tiff` | Prey field and assignment probability in the reference period 2021 (prey composition at genus level, used in all analyses) |
| `prey_fields_2021/predicted_clusters_fam.tiff`, `_sp.tiff`, `MaxProb_fam.tiff`, `_sp.tiff` | The same at family and species level; loaded with the 2021 maps in scripts 5 and 6 but not used in the analyses |
| `environment_500m/` | Environmental layers used for mapping and plotting (bathymetry `Bat_AUS_reproj_500`, slope, distance to shore, benthic habitat cover, sea surface temperature, salinity, chlorophyll, suspended matter) |
| `kde90/kde_90_Ea_98/`, `kde90/kde_90_We_98/` | Core study area of the eastern and western gulf: 90% kernel density estimate of all survey locations 1998–2024 (shapefiles) |
| `effort/X<year>.tif` | Number of surveys (all activities, no resights) per cell and year, 1998–2025 |
| `coastline/AUS_complete.shp` | Coastline of Australia (shapefile) |
| `ROI_GRS80.RData` | Region of interest (extent of the study area) used to crop the maps |

## Stable isotopes (`isotopes/Database_Tursiops SI-Results_WSB&ESB_1.csv`)

δ¹⁵N and δ¹³C of skin samples of identified dolphins of both gulfs, one row per sample, with sample and individual information (sample numbers, %N, %C, `N` = δ¹⁵N, `C_(normalized)` = lipid-normalised δ¹³C, C/N, dolphin ID (the same `ANON####` codes as in the compiled data set; `n/a` = unidentified), sex, alliance (names replaced by `removed`), site, sampling location, date and year, storage and lipid extraction). `scripts/7a_IsotopeDataImport.R` selects the lipid-extracted samples of identified individuals, applies the Suess correction to δ¹³C (−0.022‰ per year, referenced to 2009) and writes the data set used in `7b_StableIsotopeAnalysis.Rmd`.
