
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

# Modified: Dec 6, 2026

# =============================================================================

# ----------------------------------------------------------------------------- #
# LOAD PACKAGES
# ----------------------------------------------------------------------------- #

# install.packages() downloads the packages from CRAN.
# Please run this once per computer. After that, when running this analysis 
# script, skip this line (or put a # in front of it) and start from the 
# library() lines.
# install.packages(c("dplyr", "ggplot2", "lme4", "here"))
#   Plyfaa: "Download and install dplyr, ggplot2, lme4 and here."
#   GIVES YOU: nothing is stored. While it runs, R prints download messages.
#     The packages stay on the computer, so you only need this once.

# library() turns an installed package on for this R session.
# dplyr -> filter(), group_by(), summarise(), select(), the pipe %>%.
library(dplyr) # This contains functions for picking rows and summarizing tables
#   Plyfaa: "Turn on the dplyr package."
#   GIVES YOU: nothing is stored. It prints this message. It looks like a
#   warning, but it is normal:
#     Attaching package: 'dplyr'
#     The following objects are masked from 'package:stats':
#         filter, lag
#     The following objects are masked from 'package:base':
#         intersect, setdiff, setequal, union
#   "Masked" means dplyr has functions with the same names as ones R already
#   has (in R's built-in packages stats and base). From now on R uses
#   dplyr's versions. For example, the built-in filter() is for time series;
#   dplyr's filter() keeps rows of a table.

# ggplot2 -> for every plot below. Reference pages: https://ggplot2.tidyverse.org/reference/
library(ggplot2) # Functions for making plots
#   Plyfaa: "Turn on the ggplot2 package."
#   GIVES YOU: nothing is stored and nothing prints.

# lme4 -> glmer() fits a logistic regression with a random intercept for each 
# participant. 
# Bates, D., Maechler, M., Bolker, B., & Walker, S. (2015). Fitting linear
# mixed-effects models using lme4. Journal of Statistical Software, 67(1).
# https://doi.org/10.18637/jss.v067.i01
library(lme4) # fits the statistical model glmer() that will be used for the analysis
#   Plyfaa: "Turn on the lme4 package."
#   GIVES YOU: nothing is stored. It prints "Loading required package:
#   Matrix". lme4 needs another package called Matrix, so it turns that on
#   too. This is normal.

# here -> here("data", "raw") builds the path .../su2025/data/raw for any computer.
# It finds the su2025 folder by looking for su2025.Rproj, so no setwd() is needed.
# https://here.r-lib.org/
library(here) # builds file paths beginning from the su2025 folder 
#   Plyfaa: "Turn on the here package."
#   GIVES YOU: nothing is stored. It prints:
#     here() starts at /Users/plyfaa/Documents/su2025
#   That is where su2025 is on my computer. On someone else's computer it
#   shows wherever they saved su2025.
here()  # prints the folder R currently is working from (should ideally in in /su2025). 
#   Plyfaa: "Show me the project folder that here found."
#   GIVES YOU: one piece of text, the folder's path:
#     [1] "/Users/plyfaa/Documents/su2025"
#   [1] means "this is the 1st value". It is not part of the answer.
#   The quotes "" mean the answer is text.

# ----------------------------------------------------------------------------- #
# READ THE DATA 
# ----------------------------------------------------------------------------- #

# Same structure as Schork, "Import & Merge Multiple CSV Files in R" (Statistics
# Globe, Example 1). https://statisticsglobe.com/merge-csv-files-in-r

#list.files() with pattern and full.names = TRUE, then lapply() to read each file, 
# then use bind_rows() to stack all the files into one table.

# data/raw/ holds the raw DataPipe files! They include SONA IDs. git ignores
# this folder (see .gitignore). They never go on GitHub, in permanent record. 
data_folder <- here("data", "raw") # path to the raw files (only on my computer)
#   Plyfaa: "data_folder gets the path su2025/data/raw."
#   GIVES YOU: one piece of text called data_folder. Nothing prints, because
#     of the <-. It holds "/Users/plyfaa/Documents/su2025/data/raw".

if (dir.exists(data_folder)) { # TRUE only on my computer
  #   Plyfaa: "If the data/raw folder exists, run the part inside { }.
  #   Otherwise, skip down to the else part."
  #   GIVES YOU: nothing is stored and nothing prints. It only decides which
  #     part runs.
  
  # Same structure as Schork, "Import & Merge Multiple CSV Files in R" (Statistics
  # Globe, Example 1). list.files() with pattern and full.names = TRUE, then lapply()
  # to read each file, bind_rows() to stack the files
  # https://statisticsglobe.com/merge-csv-files-in-r
  # pattern = "_trials.csv" keeps only the trials files (not _session or _raw).
  # full.names = TRUE gives the whole path, so read.csv() can find each file.
  files <- list.files(data_folder, pattern = "_trials.csv", full.names = TRUE) # One file per session is saved
  #   Plyfaa: "files gets a list of every file in data/raw whose name has
  #   _trials.csv in it, with the whole path."
  #   GIVES YOU: a list of 72 file paths (one per person), called files.
  #     Nothing prints, because of the <-. The first one ends in
  #     su2025_exp1a_main_2026-11-13_afh0woxejx_trials.csv.
  
  # Read one file and label its batch. Only the second version of the task (with the
  # pause screen after a missed trial) saves a column called "pause_before_ms", a
  # file with that column is from the second batch (Nov 17). A file without
  # it is from the first (Nov 13 to 16).
  read_one_file <- function(f) { # a small function; f is one file path
    d <- read.csv(f) # read one person's file into a table called d
    d$batch <- ifelse("pause_before_ms" %in% names(d), "second", "first") # label the batch
    d # the last line is what the function gives back: the table
  } # end of the function
  #   Plyfaa: "read_one_file is a recipe. Given one file path f: read the
  #   file into a table d; add a column batch that says second if the file
  #   has a pause_before_ms column, otherwise first; give back d."
  #   GIVES YOU: a function called read_one_file. Nothing prints.

# lapply() runs read_one_file() on every file and returns a list of tables.
# bind_rows() stacks them into one table, matching columns by name. First-batch
# files have no pause_before_ms column; bind_rows() fills it with NA for them.
# (Base R's rbind() stops with an error here, because the files don't all have
# the same columns.) https://dplyr.tidyverse.org/reference/bind_rows.html
trials <- bind_rows(lapply(files, read_one_file)) # 72 tables -> one table of 6,840 rows
#   Plyfaa: "Run read_one_file on each of the 72 files, stack the 72 tables
#   on top of each other, and call the result trials."
#   GIVES YOU: a table called trials. Nothing prints. 6,840 rows (72 people
#     x 95 trials) and 55 columns (53 from the files + pause_before_ms +
#     batch). First-batch people get NA in pause_before_ms.

# Keep only the columns the analysis uses. sona_id is not listed, so it is dropped.
# subject_id is a random 10-character code the task makes for each session.
trials <- select(trials, subject_id, batch, trial_number, # keep these columns...
                 trial_kind, stim_id, congruency, analyzed_stimulus, timed_out, accuracy, rt_ms) # ...in this order
#   Plyfaa: "From trials, keep only these 10 columns, and save the result as
#   trials again."
#   GIVES YOU: trials again, now 6,840 rows and 10 columns (was 55). Nothing
#     prints. One row = one trial. Row 1: person afh0woxejx, first batch,
#     trial 1, object 44, congruency 0.14, analyzed, answered, correct,
#     1,396 ms.

# Save the anonymous version --> This file goes on GitHub
# row.names = FALSE stops R from adding a column of row numbers.
write.csv(trials, here("data", "su2025_exp1a_trials-anon.csv"), row.names = FALSE) # save the anonymous table
#   Plyfaa: "Save trials as a CSV file in su2025/data, called
#   su2025_exp1a_trials-anon.csv, without row numbers."
#   GIVES YOU: a file on the computer, data/su2025_exp1a_trials-anon.csv.
#     Nothing prints and nothing new is stored in R. It replaces the file
#     every time I run the script.

} else { # no data/raw folder: anyone else's computer
  # The else line here is what lets anyone else run the analysis 
  # (without the data/raw/ folder locally)
  trials <- read.csv(here("data", "su2025_exp1a_trials-anon.csv")) # read the anonymous file from GitHub
} # end of if/else
#   Plyfaa: "Otherwise (no raw folder), trials gets the anonymous CSV."
#   GIVES YOU: trials. Either way (raw files or anonymous CSV) it is the
#     same table: 6,840 rows, 10 columns. Nothing prints.

# ----------------------------------------------------------------------------- #
# ONLY PARTICIPANTS WHO PASSED THE CATCH TRIALS
# ----------------------------------------------------------------------------- #
# Catch trials are there to determine whether the participant was paying attention 
# An example of a catch trial -> people see a room and then pick the room's name (e.g., kitchen
# or bathroom) instead of an object. 
# The paper says its 69 participants "passed the catch trials" (p. 1743) but does
# not give the cutoff, so I require all 6 correct (preregistered).
# A catch trial with no answer has accuracy = NA. na.rm = TRUE skips it, so it does
# not count as correct.

passed <- trials %>% # start from all 6,840 rows, and then...
  filter(trial_kind == "catch") %>% # catch trials only
  group_by(subject_id) %>% # one row per person
  summarise(n_right = sum(accuracy == 1, na.rm = TRUE)) %>% # count correct catch answers
  filter(n_right == 6) # keep only perfect scores
#   Plyfaa: "passed gets: take trials, and then keep only the catch trials,
#   and then split them by person, and then count each person's correct
#   answers, and then keep the people with 6."
#   GIVES YOU: a table called passed. Nothing prints, because of the <-.
#     45 rows (one per person who got all 6 catch trials right), 2 columns.
#     Each row: a subject_id (e.g., 0lhallcrtq) and n_right = 6.
#     Rows: 6,840 -> 432 catch trials -> 72 people -> 45 with 6 of 6.
#     27 people removed: 16 got 5 of 6, 8 got 4, 3 got 3.

# ----------------------------------------------------------------------------- #
# ONLY TRIALS RELEVANT TO ANALYSIS
# ----------------------------------------------------------------------------- #

main <- trials %>% # start from all 6,840 rows, and then...
  filter(subject_id %in% passed$subject_id, # people who passed
         trial_kind == "main", # no catch trials 
         analyzed_stimulus == 1, # the 76 objects the paper analyzed
         timed_out == 0) %>% # answered within the set 2.5 seconds
  group_by(subject_id) %>%  # each person separately
  filter(abs(rt_ms - mean(rt_ms)) <= 2 * sd(rt_ms)) %>% # drop RTs > 2 SD from their own mean
  ungroup() # back to one table, no groups
#   Plyfaa: "main gets: take trials, and then keep rows from people who
#   passed, on main trials, on analyzed objects, with an answer; and then
#   split by person; and then keep each person's trials whose RT is within 2
#   SD of that person's own mean RT; and then remove the split."
#   GIVES YOU: a table called main. Nothing prints. 3,195 rows (trials) from
#     45 people, 10 columns (the same columns as trials). The models use
#     this table.
#     Rows: 6,840 -> 4,275 (people who passed) -> 4,005 (main trials)
#     -> 3,420 (the 76 analyzed objects) -> 3,332 (88 no-answer trials gone)
#     -> 3,195 (137 RTs more than 2 SD from the person's own mean gone: 136
#     slow, 1 fast). 75.3% of the 3,195 trials are correct.



###################################
# relevant to main analysis code no. 
main %>% group_by(batch) %>% summarise(people = n_distinct(subject_id), trials = n()) # what data is left??
#   Plyfaa: "Take main, split it by batch, and for each batch count the
#   different people and the rows."
#   GIVES YOU: no <- at the start, so nothing is stored. It prints:
#     # A tibble: 2 × 3 <- 2 rows, 3 columns
#       batch  people trials
#       <chr>   <int>  <int>
#     1 first       9    608 <- first batch: 9 people, 608 trials in the model
#     2 second     36   2587 <- second batch: 36 people, 2,587 trials
#     Before any exclusions there were 16 people in the first batch and 56
#     in the second.
# Mean reaction time for first and second batch 
rt <- summarise(group_by(main, batch), mean_rt = mean(rt_ms) / 1000) # mean RT in seconds
#   Plyfaa: "rt gets: split main by batch, and for each batch take the mean
#   RT, divided by 1,000 to turn ms into seconds."
#   GIVES YOU: a table called rt. Nothing prints. 2 rows (one per batch), 2
#     columns: first 1.06 s, second 0.945 s (the second batch was about
#     110 ms faster).


# ----------------------------------------------------------------------------- #
# PLOTS
# ----------------------------------------------------------------------------- #

# 1. Accuracy by congruency. Each dot is one of the 76 objects, averaged across
# everyone who saw it
# The original's version of this plot is Figure 2E in the paper (p. 1744).
ggplot(data = main, mapping = aes(x = congruency, y = accuracy * 100)) + # data and axes; accuracy as %
  stat_summary(aes(group = stim_id), fun = "mean", geom = "point") + # one dot per object
  geom_smooth(method = "lm", formula = y ~ poly(x, 2), se = FALSE) + # U-shaped curve
  labs(x = "Scene-object congruency", y = "Accuracy (% correct)") + # axis titles
  theme_classic() # plain white background, no grid lines
#   Plyfaa: "Plot 1 is my version of the paper's Figure 2E. Each dot is one
#   object's accuracy across people, against its congruency. The curve is a
#   quadratic line, so you can see the U."
#   GIVES YOU: a plot.
#     x axis: "Scene-object congruency", from -0.04 to 0.92.
#     y axis: "Accuracy (% correct)".
#     76 black dots, from 40% (object 87, congruency 0) up to 97.7%
#     (objects 81 and 85, congruency 0.06 and 0.10).
#     A blue curve shaped like a U: about 87% at the lowest congruency, down
#     to about 71% near the middle (congruency 0.42), and back up to about
#     90% at the highest.

# 2. Mean reaction time by batch, in seconds (rt_ms / 1000)
ggplot(data = main, # analysis trials
       mapping = aes(x = batch, y = rt_ms / 1000, fill = batch)) + # batch on x, RT in seconds on y, one color per batch
  stat_summary(fun = "mean", geom = "bar") + # bar height = mean RT
  labs(x = "Batch", y = "Mean reaction time (in seconds)") + # axis titles
  theme_classic() + theme(legend.position = "none") # plain look; no legend
#   Plyfaa: "Plot 2 shows the mean RT of each batch as a bar."
#   GIVES YOU: a plot with two bars. "first" (red) is 1.06 s tall. "second"
#     (teal) is 0.95 s tall. Same numbers as rt above.

# 3. Trials with no answer by batch. Uses trials (everyone, all 95 trials), because
# main already has the missed trials removed. timed_out is 1 or 0, so its mean x 100
# is the percent of trials with no answer. Expect about 6.1% and 1.9%.
ggplot(data = trials, # all 72 people, all trials
       mapping = aes(x = batch, # batch on x
                     y = timed_out * 100, # 0 or 100 per trial
                     fill = batch)) + # one color per batch
  stat_summary(fun = "mean", # mean of 0s and 100s = percent with no answer
               geom = "bar") + # drawn as a bar
  labs(x = "Batch", y = "Trials with no answer (%)") + # axis titles
  theme_classic() + # plain look
  theme(legend.position = "none") # no legend
#   Plyfaa: "Plot 3 shows the percent of trials with no answer in each
#   batch, using everyone's trials."
#   GIVES YOU: a plot with two bars. "first": 6.1% (93 of 1,520 trials had
#     no answer, about 6 in every 100). "second": 1.9% (103 of 5,320, about
#     2 in every 100).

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

components <- poly(main$congruency, 2) # two columns: linear and quadratic parts of congruency
#   Plyfaa: "components gets the linear and quadratic parts of the
#   congruency column."
#   GIVES YOU: a table of numbers (a matrix) called components. Nothing
#     prints. 3,195 rows (one per trial), 2 columns. The numbers are tiny
#     (row 1: -0.0165 and 0.0020), so the next two lines rescale them.
main$lin  <- as.numeric(scale(components[, 1])) # linear component
main$quad <- as.numeric(scale(components[, 2])) # quadratic component
#   Plyfaa: "Make a new column lin in main: column 1 of components,
#   standardized. Make a new column quad: column 2, standardized."
#   GIVES YOU: two new columns in main (main now has 12 columns). Nothing
#     prints. Each has mean 0 and SD 1. Row 1: congruency 0.14 -> lin -0.935,
#     quad 0.111. quad is lowest in the middle of congruency (about -0.94)
#     and high at both ends (2.07 at the lowest, 3.29 at the highest).

# The linear and quadratic model. family = binomial makes it logistic regression.
# (1 | subject_id) is a random intercept. Each person gets their own baseline as accuracy. 
linear_model <- glmer(accuracy ~ lin + (1 | subject_id), # accuracy predicted by lin, plus a baseline per person
                      data = main, family = binomial) # straight line only
quadratic_model <- glmer(accuracy ~ lin + quad + (1 | subject_id), # same plus quad
                         data = main, family = binomial) # straight line + U
#   Plyfaa (quadratic model): "quadratic_model gets a logistic mixed model
#   where accuracy is predicted by lin and quad, with a separate intercept
#   for each person, using the table main."
#   GIVES YOU: two fitted models, linear_model and quadratic_model. Nothing
#     prints. quadratic_model: intercept 1.144, lin -0.032, quad 0.294.
#     People's baselines vary with an SD of 0.16. 3,195 trials, 45 people.
#     linear_model: intercept 1.122, lin -0.040 (no quad).

# Does the quadratic model fit better? 
# anova() runs a likelihood ratio test
comparison <- anova(linear_model, quadratic_model) # likelihood ratio test
comparison # print the table
# Expect Chisq = 43.92, Df = 1, Pr(>Chisq) < .001. Paper: chi-square(1) = 90.86, p < .001
#   Plyfaa: "comparison gets the test of linear_model against
#   quadratic_model. Then print it."
#   GIVES YOU: a table called comparison (2 rows, one per model; 8 columns).
#     It prints:
#     Data: main
#     Models:
#     linear_model: accuracy ~ lin + (1 | subject_id)
#     quadratic_model: accuracy ~ lin + quad + (1 | subject_id)
#                     npar    AIC    BIC  logLik -2*log(L) Chisq Df Pr(>Chisq)
#     linear_model       3 3575.1 3593.3 -1784.5    3569.1
#     quadratic_model    4 3533.2 3557.4 -1762.6    3525.2 43.92  1  3.421e-11 ***
#     ---
#     Signif. codes:  0 '***' 0.001 '**' 0.01 '*' 0.05 '.' 0.1 ' ' 1
#   npar 3 and 4: how many things each model estimates (quad is the 1 extra).
#   AIC and BIC: fit scores, lower = better. The quadratic model is lower on
#     both (by 41.9 and 35.9).
#   logLik: how well each model fits, closer to 0 = better. -2*log(L) is
#     -2 x logLik, so smaller = better.
#   Chisq 43.92: how much the fit improves when quad is added. Df 1: one
#     thing added.
#   Pr(>Chisq) 3.421e-11 = 0.00000000003421: the p value. *** = p < .001.

# The paper reports ΔAIC and ΔBIC (linear minus quadratic, above 0 = quadratic fits better)
delta_AIC <- comparison$AIC[1] - comparison$AIC[2] # linear AIC minus quadratic AIC
delta_BIC <- comparison$BIC[1] - comparison$BIC[2] # linear BIC minus quadratic BIC
delta_AIC # expect 41.92; paper 88.86
delta_BIC # expect 35.85; paper 82.30
#   Plyfaa: "delta_AIC gets the 1st AIC in the table minus the 2nd AIC.
#   delta_BIC: the same for BIC. Then print both."
#   GIVES YOU: two single numbers, delta_AIC and delta_BIC. They print:
#     [1] 41.92011 <- ΔAIC = 41.92. The quadratic model's AIC is 41.92
#       points lower (lower = better). Above 10 = strong support for the
#       quadratic model.
#     [1] 35.85077 <- ΔBIC = 35.85. The quadratic model's BIC is 35.85
#       points lower. Above 10 = very strong evidence. BIC is the stricter
#       test (a bigger penalty per parameter), and it still clearly prefers
#       the quadratic model.
#     [1] just means "1st value".

# -----------------------------------------------------------------------------
# The numbers for each component
# -----------------------------------------------------------------------------
# β, 95% Wald CI (β ± 1.96 × SE), and odds ratio (exp(β)).

estimates <- fixef(quadratic_model) # β for the intercept, lin and quad
#   Plyfaa: "estimates gets the fixed-effect betas of the quadratic model."
#   GIVES YOU: 3 numbers with names, called estimates. Nothing prints.
#     (Intercept) 1.144, lin -0.032, quad 0.294.
se <- sqrt(diag(vcov(quadratic_model))) # standard error of each β
#   Plyfaa (inside out): "Get the variance-covariance table of the betas,
#   take its diagonal, take the square root, and call it se."
#   GIVES YOU: 3 numbers with names, called se. Nothing prints.
#     (Intercept) 0.048, lin 0.045, quad 0.047 (the same as Std. Error in
#     the summary below).
ci_table <- cbind(beta  = estimates, # column 1: the betas
                  lower = estimates - 1.96 * se, # column 2: lower end of the 95% CI
                  upper = estimates + 1.96 * se) # column 3: upper end of the 95% CI
#   Plyfaa: "ci_table gets a table with three columns: the betas, the betas
#   minus 1.96 SEs, and the betas plus 1.96 SEs."
#   GIVES YOU: a table (matrix) called ci_table, 3 rows x 3 columns. Nothing
#     prints. Row quad: 0.294, 0.202, 0.386. The next line prints it rounded.


round(ci_table, 3)# expect quad 0.294 [0.202, 0.386] (paper 0.31 [0.24, 0.37]);
# lin -0.032 [-0.120, 0.057] (paper -0.009 [-0.08, 0.06])
#   Plyfaa: "Print ci_table rounded to 3 decimals."
#   GIVES YOU: a printed table on the log-odds scale. Nothing is stored:
#                   beta  lower upper
#     (Intercept)  1.144  1.049 1.239
#     lin         -0.032 -0.120 0.057
#     quad         0.294  0.202 0.386
#   Log-odds scale, so 0 = no effect.
#   (Intercept) 1.144: about 76% correct for a typical person.
#   lin -0.032, CI includes 0: no straight-line effect (paper: -0.009).
#   quad 0.294, CI all above 0: a real U shape. Paper: 0.31 [0.24, 0.37],
#     and my 0.294 is inside their CI.
round(exp(ci_table), 2) # odds ratios: expect quad 1.34 [1.22, 1.47] (paper 1.36 [1.27, 1.45])
#   Plyfaa: "Take exp() of every number in ci_table, and print it rounded to
#   2 decimals."
#   GIVES YOU: a printed table on the odds-ratio scale. Nothing is stored:
#                 beta lower upper
#     (Intercept) 3.14  2.85  3.45
#     lin         0.97  0.89  1.06
#     quad        1.34  1.22  1.47
#   Odds-ratio scale, so 1 = no effect.
#   (Intercept) 3.14: about 3 correct answers for every wrong one.
#   lin 0.97, CI includes 1: no straight-line effect.
#   quad 1.34: 1 SD more on the U-shaped part = 34% higher odds of a correct
#     answer. Predicted: 86% correct at the lowest congruency, 70% in the
#     middle, 89% at the highest.


# Full model output -> estimates, standard errors, z values, p values
model_summary <- summary(quadratic_model) # full output of the model
model_summary # print it
#   Plyfaa: "model_summary gets the full summary of the quadratic model.
#   Then print it."
#   GIVES YOU: model_summary (a summary of the model). The second line
#   prints it:
#     Generalized linear mixed model fit by maximum likelihood (Laplace
#       Approximation) [glmerMod]
#      Family: binomial  ( logit )
#     Formula: accuracy ~ lin + quad + (1 | subject_id)
#        Data: main
#
#           AIC       BIC    logLik -2*log(L)  df.resid
#        3533.2    3557.4   -1762.6    3525.2      3191
#
#     Scaled residuals:
#         Min      1Q  Median      3Q     Max
#     -2.7676  0.3515  0.5332  0.6187  0.7147
#
#     Random effects:
#      Groups     Name        Variance Std.Dev.
#      subject_id (Intercept) 0.02501  0.1581
#     Number of obs: 3195, groups:  subject_id, 45
#
#     Fixed effects:
#                 Estimate Std. Error z value Pr(>|z|)
#     (Intercept)  1.14385    0.04849  23.591  < 2e-16 ***
#     lin         -0.03162    0.04526  -0.699    0.485
#     quad         0.29399    0.04675   6.289 3.19e-10 ***
#     ---
#     Signif. codes:  0 '***' 0.001 '**' 0.01 '*' 0.05 '.' 0.1 ' ' 1
#
#     Correlation of Fixed Effects:
#          (Intr) lin
#     lin  -0.003
#     quad  0.143  0.091
#   Random effects Std.Dev. 0.1581: people's baselines differ only a little
#     (about 73% to 79% correct, 1 SD either side of average).
#   Fixed effects: Estimate = beta, Std. Error = SE, z value = Estimate / SE,
#     Pr(>|z|) = p value.
#   quad: z = 6.29, p = 3.19e-10 = 0.000000000319 (***). lin: p = .485.
#   Number of obs: 3,195 trials from 45 people. No warnings: the model fit
#     fine.
p_values <- model_summary$coefficients[, "Pr(>|z|)"] # the p-value column
# expect quad p < .001 (paper < .001); lin p = .485 (paper .79)
#   Plyfaa: "p_values gets the p-value column of the fixed-effects table."
#   GIVES YOU: 3 numbers with names, called p_values. Nothing prints.
#     (Intercept) 4.75e-123 (tiny), lin 0.485, quad 3.19e-10
#     (0.000000000319).


# The three preregistered replication criteria
replicated <- estimates["quad"] > 0 & # the U shape is present
  p_values["quad"] < .05 & # quadratic β has p < .05
  comparison$`Pr(>Chisq)`[2] < .05 # quadratic model fits better
replicated # expect TRUE
#   Plyfaa: "replicated gets: (quad's beta is above 0) AND (quad's p value
#   is below .05) AND (the model comparison's p value is below .05). Then
#   print it."
#   GIVES YOU: one TRUE or FALSE, called replicated. The last line prints:
#     quad
#     TRUE
#     TRUE = all three criteria are met, so the result replicated. "quad" on
#     top is only a label R carried over from estimates["quad"].

# -----------------------------------------------------------------------------
# How much data went into the model
# -----------------------------------------------------------------------------

# Each step applies one more filter than the step before and counts what is left.
kept_people <- filter(trials, subject_id %in% passed$subject_id) # passed catch trials
step_items  <- filter(kept_people, trial_kind == "main", analyzed_stimulus == 1) # 76 analyzed objects
step_answer <- filter(step_items, timed_out == 0) # answered within 2.5 s
#   Plyfaa: "kept_people gets the rows of people who passed. step_items
#   gets the main trials on analyzed objects from those. step_answer gets
#   the answered trials from those."
#   GIVES YOU: three tables. Nothing prints. kept_people 4,275 rows
#     (45 x 95), step_items 3,420 (45 x 76), step_answer 3,332.

data.frame( # makes a small table to print
  step = c("Completed the task", # step names, one per row: row 1
             "Answered all 6 catch trials correctly", # row 2
             "Trials on the 76 analyzed objects", # row 3
             "Answered within 2,500 ms", # row 4
             "Within 2 SD of the person's own mean RT"), # row 5
  
  people = c(n_distinct(trials$subject_id), nrow(passed), n_distinct(step_items$subject_id), # people at rows 1, 2, 3
             n_distinct(step_answer$subject_id), n_distinct(main$subject_id)), # people at rows 4, 5
  
  trials = c(NA, NA, nrow(step_items), nrow(step_answer), nrow(main))) # trials at each row (NA = not counted)
#   Plyfaa: "Make and print a table with three columns: the step name, the
#   number of people, and the number of trials."
#   GIVES YOU: no <- at the start, so nothing is stored. It prints:
#                                          step people trials
#     1                      Completed the task     72     NA
#     2   Answered all 6 catch trials correctly     45     NA
#     3       Trials on the 76 analyzed objects     45   3420
#     4                Answered within 2,500 ms     45   3332
#     5 Within 2 SD of the person's own mean RT     45   3195
#   72 people did the task. 45 passed the catch trials (27 excluded). It
#   stays at 45 people after that: no one lost all their trials. The trials
#   go 3,420 -> 3,332 (88 with no answer) -> 3,195 (137 with unusual RTs).
#   In total, 225 of the 3,420 trials (6.6%) were removed.

# expect 72 people; 45 people; 3,420 trials; 3,332 trials; 3,195 trials

main %>% group_by(batch) %>% summarise(people = n_distinct(subject_id), trials = n()) # people and trials per batch, again
# expect first: 9 people, 608 trials; second: 36 people, 2,587 trials
#   GIVES YOU: the same table as the same line earlier in the script:
#     # A tibble: 2 × 3
#       batch  people trials
#       <chr>   <int>  <int>
#     1 first       9    608
#     2 second     36   2587
