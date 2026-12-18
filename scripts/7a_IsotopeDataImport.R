# Analyses for Bizzozzero et al., "Environmental DNA reveals individual specialisation, social assortment, and site fidelity across a marine heatwave in dolphins".
# Run from the scripts/ folder of the repository (working directory = scripts/).
#
# Stable isotope data: import and clean-up of the skin biopsy results (1997-2009).
# Output: WESB_data.csv, the input of 7b_StableIsotopeAnalysis.Rmd.

library(ggplot2)
library(tidyverse)
library(dplyr)
library(plyr)

out_dir <- "../output/7_StableIsotopes/"; dir.create(out_dir, recursive = TRUE, showWarnings = FALSE)
data = read_csv("../data/isotopes/Database_Tursiops SI-Results_WSB&ESB_1.csv")
names(data)

data_sub = dplyr::select(data,d15N = N, d13C=`C_(normalized)`, sex = Sex, sponger = Sponger, 
                         alliance = Alliance, site = `Shark bay site`, year = `Sampling year`, 
                         lat = Latitude, lon = Longitude, age, ID = `Dolphin ID`,
                         LE = `Lipid extraction (yes/no)`, DMSO = `Sample stored in DMSO (yes/no)` )

# Suess correction (-0.022 per mil per year, referenced to 2009): atmospheric d13C decreases over time,
# so samples taken before 2009 are made more negative by 0.022 per mil for every year before 2009
data_sub$Suess_d13C = data_sub$d13C + (-0.022*(2009-data_sub$year))

data_sub$year = as.factor(data_sub$year)
data_sub$sex = as.factor(data_sub$sex)
data_sub$sponger = as.factor(data_sub$sponger)
data_sub$lat = as.numeric(data_sub$lat)
data_sub$lon = as.numeric(data_sub$lon)
data_sub$gulf = ifelse(grepl("ESB", data_sub$site), "ESB", "WSB")

#remove unidentified individual
data_sub = filter(data_sub,!ID=="n/a")


#remove animals without lipid extraction
filter(data_sub, LE=="no")
data_sub = filter(data_sub, LE=="yes")

#assess consistency of results of dolphins extracted multiple times
dub<-data_sub %>%  group_by(ID) %>% filter(n() > 1) %>% ungroup()  
dub_diff<-data_sub %>%  group_by(ID)%>% dplyr::reframe(diffN = abs(diff(d15N)),
                                                       diffC = abs(diff(Suess_d13C)))
# exclude animals with large inconsistencies (over 1)
exclude<- dub_diff%>%  filter(diffN > 1 | diffC > 1) %>% dplyr::select(ID)
data_sub <- data_sub[!data_sub$ID %in% exclude$ID,]

#calculate average N and C values for dolphins sampled multiple times
data_sum = group_by(data_sub, ID)%>%
  dplyr::summarize(md15N = mean(d15N), md13C = mean(Suess_d13C))

#remove duplicates
data_uniq = data_sub[!duplicated(data_sub$ID), ]
data_sub2 = right_join(data_uniq, data_sum)


#remove outlier (values of 13 are unrealistic for SB)
data_sub2 = filter(data_sub2,!ID=="ANON0877") # is anyways not part of the analysis based on behav.
boxplot(data_sub2$d15N ~data_sub2$DMSO)
boxplot(data_sub2$d15N ~data_sub2$gulf)

#split by gulf
data_sub2_WSB <- data_sub2[data_sub2$gulf=="WSB",]
data_sub2_ESB <- data_sub2[data_sub2$gulf=="ESB",]


write.csv(data_sub2, file = paste0(out_dir, "WESB_data.csv"), row.names = F)
