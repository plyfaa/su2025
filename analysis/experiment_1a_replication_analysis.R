
# =============================================================================
# Su, Qiu & Ding (2025), Experiment 1a: replication analysis 

# Written by Plyfaa Suwanamalik-Murphy & assisted with Claude Opus 5.5 
# =============================================================================

# ----------------------------------------------------------------------------- #
# LOAD PACKAGES
# ----------------------------------------------------------------------------- #

install.packages(c("dplyr", "ggplot2", "lme4", "here"))

library(dplyr) # functions for picking rows and summarizing tables
library(ggplot2) # functions for making plots
library(lme4) # fits the statistical model glmer() that will be used 
library(here) # builds file paths beginning from the su2025 folder 

here()  # prints the folder R currently is working from (should ideally in in /su2025). 

# ----------------------------------------------------------------------------- #
# READ THE DATA 
# ----------------------------------------------------------------------------- #

data_folder <- here("data", "raw")
files <- list.files(data_folder, pattern = "_trials.csv", full.names = TRUE) # one file per session is saved 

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
# The paper uses "a second-order polynomial expansion of scene-object congruency"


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



