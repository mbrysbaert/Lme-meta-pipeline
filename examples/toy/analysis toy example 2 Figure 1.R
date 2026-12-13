
rm(list = ls())
source("lme_eff_sizes.R")

library(readxl)
d <- read_excel("Data Figure 1.xlsx")
d$Participant <- factor(d$Participant)
d$Age         <- factor(d$Age)
summary(d)


####################################################
## 1. Run Gaussian analysis with three packages
####################################################

library(lme4)
d_lmer <- d
contrasts(d_lmer$Age) <- c(-0.5, 0.5)
#contrasts(d_lmer$Age) <- contr.sum(2) 

set.seed(1)  # not needed, but habit
fit <- lmer(WMC ~ Age + (Age | Participant), data = d_lmer)
summary(fit)
lme_eff_sizes(fit)

# Compare to R² marginal
library(r2glmm)
r2glmm :: r2beta(fit, method="nsj") # R² = .023 agrees with R² Coefficient 1
r2glmm :: r2beta(fit, method="nsj",partial=TRUE) # R² = .023 agrees with R² Coefficient 1



library(afex)
d_afex <- d

model_afex <- mixed(
  WMC ~ Age + (Age | Participant),
  data = d_afex
)
print(model_afex)
lme_eff_sizes(model_afex)


#install.packages("devtools")
#devtools::install_github("gamlj/gamlj")
library(GAMLj3)
d_gamlj <- d
d_gamlj$Age <- as.numeric(d_gamlj$Age)
model_gamlj <- gamlj_mixed(
  formula = WMC ~ 1+ Age + (1+ Age | Participant),
  data = d_gamlj
)
print(model_gamlj)
lme_eff_sizes(model_gamlj)



