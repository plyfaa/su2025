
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

# =============================================================================

# ----------------------------------------------------------------------------- #
# LOAD PACKAGES
# ----------------------------------------------------------------------------- #

# install.packages() downloads the packages from CRAN.
# Please run this once per computer. After that, when running this analysis 
# script, skip this line (or put a # in front of it) and start from the 
# library() lines.
install.packages(c("dplyr", "ggplot2", "lme4", "here"))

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

# pattern = "_trials.csv" keeps only the trials files 
# full.names = TRUE gives the whole path, not just the file name, so read.csv() can find it.
# Note: pattern is a regular expression. A re-sent attempt or upload is saved as
# "..._trials_retry1.csv" and would NOT match. This didn't happen for any of my trials.
files <- list.files(data_folder, pattern = "_trials.csv", full.names = TRUE) # One file per session is saved 

read_one_file <- function(f) {
  d <- read.csv(f, colClasses = "character") 
  d$batch <- ifelse("pause_before_ms" %in% names(d), "second", "first") 
  d
}

# Read every one of the participants' files and then combine into one table 
trials <- bind_rows(lapply(files, read_one_file)) 

# Keep only the columns the analysis needs (sona id removed)
trials <- select(trials, subject_id, batch, trial_number, 
                 trial_kind, stim_id, congruency, analyzed_stimulus, timed_out, accuracy, rt_ms)

# Save anonymous version 
write.csv(trials, here("data", "su2025_exp1a_trials-anon.csv"), row.names = FALSE)

# ----------------------------------------------------------------------------- #
# READ ANONYMIZED DATA 
# ----------------------------------------------------------------------------- #

trials <- read.csv(here("data","su2025_exp1a_trials-anon.csv") )

# ----------------------------------------------------------------------------- #
# ONLY PARTICIPANTS WHO PASSED THE CATCH TRIALS
# ----------------------------------------------------------------------------- #
# Catch trials are there to catch to determine whether the participant was paying attention 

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

main %>% group_by(batch) %>% summarise(people = n_distinct(subject_id), trials = n()) # what data is left??

# Mean reaction time for first and second batch 
rt <- summarise(group_by(main, batch), mean_rt = mean(rt_ms) / 1000) # mean RT in seconds

# ----------------------------------------------------------------------------- #
# PLOTS
# ----------------------------------------------------------------------------- #

# -----------------------------------------------------------------

# Aspect of data #1. Attempt 1. Lab 7
# Mean reaction time in batch 1 and 2 
ggplot(data = main,
       mapping = aes(x = batch, y = rt_ms / 1000)) +
  stat_summary(fun = "mean",
               geom = "bar") +
  labs(x = "Batch", y = "Mean reaction time (in seconds)") + 
  theme_classic()

# Aspect of data #1. Attempt 2. Lab 7
# Mean reaction time in batch 1 and 2 
ggplot(data = main,
       mapping = aes(x = batch, y = rt_ms / 1000, fill = batch)) +
  stat_summary(fun = "mean",geom = "bar") +
  labs(x = "Batch", y = "Mean reaction time (in seconds)") +
  theme_classic() + theme(legend.position = "none")

# -----------------------------------------------------------------

# Aspect of data #2. Lab 7
# Trials with no answer in batch 1 and 2 
ggplot(data = trials,
       mapping = aes(x = batch,
                     y = timed_out * 100,
                     fill = batch)) +
  stat_summary(fun = "mean",
               geom = "bar") +
  labs(x = "Batch", y = "Trials with no answer (%)") +
  theme_classic() +
  theme(legend.position = "none")

# -----------------------------------------------------------------

# A version of your “key” visualization for your project. Lab 7
# Accuracy x concurrency
ggplot(data = filter(main, batch == "second"),
       mapping = aes(x = congruency,
                     y = accuracy * 100,
                     group = stim_id)) +
  stat_summary(fun = "mean",
               geom = "point") +
  geom_hline(yintercept = 50, linetype = "dashed") +
  labs(title = "Each dot is one object, averaged across participants. Second batch",
       x = "Scene-object congruency",
       y = "Accuracy (% correct)") +
  theme_classic()



# -----------------------------------------------------------------------------
# Our main test!

# A linear model versus a quadratic model...
# -----------------------------------------------------------------------------

# The outcome (accuracy) is 1 or 0. I will use LOGISTIC regression. 
# This predicts the chance of a 1 (which is a correct answer).

# -----------------------------------------------------------------------------
# The numbers for each component
# -----------------------------------------------------------------------------

# -----------------------------------------------------------------------------
# How much data went into the model
# -----------------------------------------------------------------------------
