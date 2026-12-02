
# =============================================================================

# Su, Z., Qiu, Y., & Ding, X. (2025). Experiment 1a: replication analysis 
# Unifying scene-object congruency and incongruency benefits in object perception. 
# Journal of Experimental Psychology: General, 154(6), 1740-1759. 
# https://doi.org/10.1037/xge0001761
# Their analysis is described on p. 1745, results on pp. 1745-1746.

# HOW TO RUN IT
# Open su2025.Rproj (or the su2025 folder in VS Code), open this file, and run
# it top to bottom (Cmd+Shift+S runs the whole file, Cmd+Enter runs one line).

# SOURCES IN THE COMMENTS
# Experimentology (Frank et al., 2025, https://experimentology.io)
# Additionally, I cite public pages that use the same functions in the same order 

# Written by Plyfaa Suwanamalik-Murphy & assisted with Claude Opus 5.5 

# Modified: Dec 2, 2026

# =============================================================================

# ----------------------------------------------------------------------------- #
# LOAD PACKAGES
# ----------------------------------------------------------------------------- #

# install.packages() downloads the packages from CRAN.
# Please run this once per computer. After that, when running this analysis 
# script, skip this line (or put a # in front of it) and start from the 
# library() lines.
# install.packages(c("dplyr", "ggplot2", "lme4", "here"))

# library() turns an installed package on for this R session.
# dplyr -> filter(), group_by(), summarise(), select(), the pipe %>%.
library(dplyr) # This contains functions for picking rows and summarizing tables

# ggplot2 -> for every plot below. Reference pages: https://ggplot2.tidyverse.org/reference/
library(ggplot2) # Functions for making plots

# lme4 -> glmer() fits a logistic regression with a random intercept for each 
# participant. 
# Bates, D., Maechler, M., Bolker, B., & Walker, S. (2015). Fitting linear
# mixed-effects models using lme4. Journal of Statistical Software, 67(1).
# https://doi.org/10.18637/jss.v067.i01
library(lme4) # fits the statistical model glmer() that will be used for the analysis

# here -> here("data", "raw") builds the path .../su2025/data/raw for any computer.
# It finds the su2025 folder by looking for su2025.Rproj, so no setwd() is needed.
# https://here.r-lib.org/
library(here) # builds file paths beginning from the su2025 folder 
here()  # prints the folder R currently is working from (should ideally in in /su2025). 

# ----------------------------------------------------------------------------- #
# READ THE DATA 
# ----------------------------------------------------------------------------- #

# Same structure as Schork, "Import & Merge Multiple CSV Files in R" (Statistics
# Globe, Example 1). https://statisticsglobe.com/merge-csv-files-in-r

#list.files() with pattern and full.names = TRUE, then lapply() to read each file, 
# then use bind_rows() to stack all the files into one table.

# data/raw/ holds the raw DataPipe files! They include SONA IDs. git ignores
# this folder (see .gitignore). They never go on GitHub, in permanent record. 
data_folder <- here("data", "raw")

if (dir.exists(data_folder)) {
  
  # Same structure as Schork, "Import & Merge Multiple CSV Files in R" (Statistics
  # Globe, Example 1). list.files() with pattern and full.names = TRUE, then lapply()
  # to read each file, bind_rows() to stack the files
  # https://statisticsglobe.com/merge-csv-files-in-r
  # pattern = "_trials.csv" keeps only the trials files (not _session or _raw).
  # full.names = TRUE gives the whole path, so read.csv() can find each file.
  files <- list.files(data_folder, pattern = "_trials.csv", full.names = TRUE) # One file per session is saved
  
  # Read one file and label its batch. Only the second version of the task (with the
  # pause screen after a missed trial) saves a column called "pause_before_ms", a
  # file with that column is from the second batch (Nov 17). A file without
  # it is from the first (Nov 13 to 16).
  read_one_file <- function(f) {
    d <- read.csv(f)
    d$batch <- ifelse("pause_before_ms" %in% names(d), "second", "first")
    d
  }

# lapply() runs read_one_file() on every file and returns a list of tables.
# bind_rows() stacks them into one table, matching columns by name. First-batch
# files have no pause_before_ms column; bind_rows() fills it with NA for them.
# (Base R's rbind() stops with an error here, because the files don't all have
# the same columns.) https://dplyr.tidyverse.org/reference/bind_rows.html
trials <- bind_rows(lapply(files, read_one_file))

# Keep only the columns the analysis uses. sona_id is not listed, so it is dropped.
# subject_id is a random 10-character code the task makes for each session.
trials <- select(trials, subject_id, batch, trial_number, 
                 trial_kind, stim_id, congruency, analyzed_stimulus, timed_out, accuracy, rt_ms)

# Save the anonymous version --> This file goes on GitHub
# row.names = FALSE stops R from adding a column of row numbers.
write.csv(trials, here("data", "su2025_exp1a_trials-anon.csv"), row.names = FALSE)

} else {
  # The else line here is what lets anyone else run the analysis 
  # (without the data/raw/ folder locally)
  trials <- read.csv(here("data", "su2025_exp1a_trials-anon.csv"))
}

# ----------------------------------------------------------------------------- #
# ONLY PARTICIPANTS WHO PASSED THE CATCH TRIALS
# ----------------------------------------------------------------------------- #
# Catch trials are there to catch to determine whether the participant was paying attention 
# An example of a catch trial -> people see a room and then pick the room's name (e.g., kitchen
# or bathroom) instead of an object. 
# The paper says its 69 participants "passed the catch trials" (p. 1743) but does
# not give the cutoff, so I require all 6 correct (preregistered).
# A catch trial with no answer has accuracy = NA. na.rm = TRUE skips it, so it does
# not count as correct.

passed <- trials %>%
  filter(trial_kind == "catch") %>% # catch trials only
  group_by(subject_id) %>% # one row per person
  summarise(n_right = sum(accuracy == 1, na.rm = TRUE)) %>% # count correct catch answers
  filter(n_right == 6) # keep only perfect scores

# ----------------------------------------------------------------------------- #
# ONLY TRIALS RELEVANT TO ANALYSIS
# ----------------------------------------------------------------------------- #

main <- trials %>%
  filter(subject_id %in% passed$subject_id, # people who passed
         trial_kind == "main", # no catch trials 
         analyzed_stimulus == 1, # the 76 objects the paper analyzed
         timed_out == 0) %>% # answered within the set 2.5 seconds
  group_by(subject_id) %>%  # each person separately
  filter(abs(rt_ms - mean(rt_ms)) <= 2 * sd(rt_ms)) %>% # drop RTs > 2 SD from their own mean
  ungroup()



###################################
# relevant to main analysis code no. 
main %>% group_by(batch) %>% summarise(people = n_distinct(subject_id), trials = n()) # what data is left??
# Mean reaction time for first and second batch 
rt <- summarise(group_by(main, batch), mean_rt = mean(rt_ms) / 1000) # mean RT in seconds


# ----------------------------------------------------------------------------- #
# PLOTS
# ----------------------------------------------------------------------------- #

# 1. Accuracy by congruency. Each dot is one of the 76 objects, averaged across
# everyone who saw it
# The original's version of this plot is Figure 2E in the paper (p. 1744).
ggplot(data = main, mapping = aes(x = congruency, y = accuracy * 100)) +
  stat_summary(aes(group = stim_id), fun = "mean", geom = "point") + # one dot per object
  geom_smooth(method = "lm", formula = y ~ poly(x, 2), se = FALSE) + # U-shaped curve
  labs(x = "Scene-object congruency", y = "Accuracy (% correct)") +
  theme_classic()

# 2. Mean reaction time by batch, in seconds (rt_ms / 1000)
ggplot(data = main,
       mapping = aes(x = batch, y = rt_ms / 1000, fill = batch)) +
  stat_summary(fun = "mean", geom = "bar") +
  labs(x = "Batch", y = "Mean reaction time (in seconds)") +
  theme_classic() + theme(legend.position = "none")

# 3. Trials with no answer by batch. Uses trials (everyone, all 95 trials), because
# main already has the missed trials removed. timed_out is 1 or 0, so its mean x 100
# is the percent of trials with no answer. Expect about 6.1% and 1.9%.
ggplot(data = trials,
       mapping = aes(x = batch,
                     y = timed_out * 100,
                     fill = batch)) +
  stat_summary(fun = "mean",
               geom = "bar") +
  labs(x = "Batch", y = "Trials with no answer (%)") +
  theme_classic() +
  theme(legend.position = "none")

# -----------------------------------------------------------------------------
# Our main test!

# A linear model versus a quadratic model...
# -----------------------------------------------------------------------------
# The outcome (accuracy) is 1 or 0. I will use LOGISTIC regression. 
# This predicts the chance of a 1 (which is a correct answer).

# The paper (p. 1745) compared a model with the linear and quadratic components of
# congruency (quadratic model) to a model with only the linear component (linear
# model), using AIC, BIC and a chi-square test. It kept a random intercept per
# participant after comparing three random-effects setups; I use that directly.

components <- poly(main$congruency, 2)
main$lin  <- as.numeric(scale(components[, 1])) # linear component
main$quad <- as.numeric(scale(components[, 2])) # quadratic component

# The linear and quadratic model. family = binomial makes it logistic regression.
# (1 | subject_id) is a random intercept. Each person gets their own baseline as accuracy. 
linear_model <- glmer(accuracy ~ lin + (1 | subject_id),
                      data = main, family = binomial) # straight line only
quadratic_model <- glmer(accuracy ~ lin + quad + (1 | subject_id),
                         data = main, family = binomial) # straight line + U

# Does the quadratic model fit better? 
# anova() runs a likelihood ratio test
comparison <- anova(linear_model, quadratic_model)
comparison
# Expect Chisq = 43.92, Df = 1, Pr(>Chisq) < .001. Paper: chi-square(1) = 90.86, p < .001

# The paper reports ΔAIC and ΔBIC (linear minus quadratic, above 0 = quadratic fits better)
delta_AIC <- comparison$AIC[1] - comparison$AIC[2]
delta_BIC <- comparison$BIC[1] - comparison$BIC[2]
delta_AIC # expect 41.92; paper 88.86
delta_BIC # expect 35.85; paper 82.30

# -----------------------------------------------------------------------------
# The numbers for each component
# -----------------------------------------------------------------------------
# β, 95% Wald CI (β ± 1.96 × SE), and odds ratio (exp(β)).

estimates <- fixef(quadratic_model) # β for the intercept, lin and quad
se <- sqrt(diag(vcov(quadratic_model))) # standard error of each β
ci_table <- cbind(beta  = estimates,
                  lower = estimates - 1.96 * se,
                  upper = estimates + 1.96 * se)


round(ci_table, 3)# expect quad 0.294 [0.202, 0.386] (paper 0.31 [0.24, 0.37]);
# lin -0.032 [-0.120, 0.057] (paper -0.009 [-0.08, 0.06])
round(exp(ci_table), 2) # odds ratios: expect quad 1.34 [1.22, 1.47] (paper 1.36 [1.27, 1.45])


# Full model output -> estimates, standard errors, z values, p values
model_summary <- summary(quadratic_model)
model_summary
p_values <- model_summary$coefficients[, "Pr(>|z|)"]
# expect quad p < .001 (paper < .001); lin p = .485 (paper .79)


# The three preregistered replication criteria
replicated <- estimates["quad"] > 0 & # the U shape is present
  p_values["quad"] < .05 & # quadratic β has p < .05
  comparison$`Pr(>Chisq)`[2] < .05 # quadratic model fits better
replicated # expect TRUE

# -----------------------------------------------------------------------------
# How much data went into the model
# -----------------------------------------------------------------------------

# Each step applies one more filter than the step before and counts what is left.
kept_people <- filter(trials, subject_id %in% passed$subject_id) # passed catch trials
step_items  <- filter(kept_people, trial_kind == "main", analyzed_stimulus == 1) # 76 analyzed objects
step_answer <- filter(step_items, timed_out == 0) # answered within 2.5 s

data.frame(
  step   = c("Completed the task",
             "Answered all 6 catch trials correctly",
             "Trials on the 76 analyzed objects",
             "Answered within 2,500 ms",
             "Within 2 SD of the person's own mean RT"),
  
  people = c(n_distinct(trials$subject_id), nrow(passed), n_distinct(step_items$subject_id),
             n_distinct(step_answer$subject_id), n_distinct(main$subject_id)),
  
  trials = c(NA, NA, nrow(step_items), nrow(step_answer), nrow(main)))

# expect 72 people; 45 people; 3,420 trials; 3,332 trials; 3,195 trials

main %>% group_by(batch) %>% summarise(people = n_distinct(subject_id), trials = n())
# expect first: 9 people, 608 trials; second: 36 people, 2,587 trials




