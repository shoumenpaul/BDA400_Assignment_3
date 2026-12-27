# AI Assistance Declaration (student review required): I used ChatGPT for
# initial function drafting, refinement, code explanation, synthetic-data and
# formula guidance, test design, debugging, documentation and Phase 9
# consolidation. Prompts used: the exact recovered prompts and key responses in
# the accompanying AI appendix (AI-001 through AI-008 and Phase 9). I verified
# outputs using Google Sheets, independent base R, and manual self-checks, as
# documented in the saved evidence. All final calculations are done by myself.
# I am responsible for the accuracy and originality of this work.
# Model/date/time labels marked for confirmation and this updated declaration
# must be personally reviewed before submission.
#
# CDI College | Data Analytics with Capstone | BDA400 Assignment 3
# Student: Shoumen Paul | December 26, 2026
# Project: Detecting Outliers in Infrastructure Asset Measurements
# Using R and AI
#
# Original natural-language task (AI-001):
# Develop an R function that identifies and removes statistical outliers from
# a numeric vector of synthetic water consumption measurements using the
# interquartile range (IQR) method while handling missing values and
# validating input arguments.
#
# Sources: uploaded 01_Original_Function.R and 02_Refined_Function.R.
# Actual executable function definitions are preserved; comments and aliases
# were added for consolidation. Previous AI draft code remains in AI appendix.
# Source this file in RStudio to run the demonstration and recheck the results.
# Previously recorded Phase 6 tests: 14 functional, 16 argument-validation,
# 6 version comparisons and 7 independent statistical checks (all PASS).
# No fresh R execution was performed by the assistant in Phase 9.
#
# SECTION 1 — Actual original implementation (Version 1.0).
remove_outliers_iqr <- function(x) {
  
  # Reject nonnumeric inputs and matrices/arrays.
  if (!is.numeric(x) || !is.null(dim(x))) {
    stop("Input must be a numeric vector.")
  }
  
  # Remove missing observations.
  x <- x[!is.na(x)]
  
  # Reject inputs with no valid observations.
  if (length(x) == 0) {
    stop("Input contains no valid observations.")
  }
  
  # Calculate the first quartile (R default type 7).
  Q1 <- quantile(x, 0.25)
  # Calculate the third quartile.
  Q3 <- quantile(x, 0.75)
  
  # Calculate the middle-half spread (IQR).
  iqr_value <- Q3 - Q1
  
  # Calculate the fixed lower fence.
  lower_bound <- Q1 - 1.5 * iqr_value
  # Calculate the fixed upper fence.
  upper_bound <- Q3 + 1.5 * iqr_value
  
  # Select observations strictly outside the fences.
  outliers <- x[
    x < lower_bound | x > upper_bound
  ]
  
  # Retain observations inside or on either fence.
  cleaned_data <- x[
    x >= lower_bound & x <= upper_bound
  ]
  
  # Return the retained values, outliers and fences as a list.
  return(list(
    cleaned_data = cleaned_data,
    outliers = outliers,
    lower_bound = lower_bound,
    upper_bound = upper_bound
  ))
}

# Retain a reference before defining the improved version.
v1_function <- remove_outliers_iqr

# SECTION 2 — Actual refined implementation (Version 2.0).
remove_outliers_iqr <- function(
    x,
    multiplier = 1.5,
    na.rm = TRUE
) {
  
  # Validate the input data
  if (!is.numeric(x) || !is.null(dim(x))) {
    stop("Input must be a numeric vector.")
  }
  
  # Validate the IQR multiplier
  if (!is.numeric(multiplier) ||
      length(multiplier) != 1 ||
      !is.finite(multiplier) ||
      multiplier <= 0) {
    stop("Multiplier must be a positive finite number.")
  }
  
  # Validate the missing-value argument
  if (!is.logical(na.rm) ||
      length(na.rm) != 1 ||
      is.na(na.rm)) {
    stop("na.rm must be TRUE or FALSE.")
  }
  
  # Record the original number of observations
  original_count <- length(x)
  
  # Identify missing observations
  missing_mask <- is.na(x)
  missing_count <- sum(missing_mask)
  
  # Handle missing values according to na.rm
  if (missing_count > 0 && !na.rm) {
    stop("Missing values found. Set na.rm = TRUE.")
  }
  
  # Preserve original observation positions
  valid_indices <- which(!missing_mask)
  
  # Remove missing observations
  valid_data <- x[valid_indices]
  
  # Reject infinite values
  if (any(!is.finite(valid_data))) {
    stop("Input contains infinite values.")
  }
  
  # Ensure enough valid observations are available
  if (length(valid_data) < 4) {
    stop("At least four valid observations are required.")
  }
  
  # Calculate quartiles using R's type 7 method
  Q1 <- unname(
    quantile(valid_data, 0.25, type = 7)
  )
  
  Q3 <- unname(
    quantile(valid_data, 0.75, type = 7)
  )
  
  # Calculate the interquartile range
  iqr_value <- Q3 - Q1
  
  # Calculate the lower and upper fences
  lower_bound <- Q1 - multiplier * iqr_value
  upper_bound <- Q3 + multiplier * iqr_value
  
  # Identify observations outside the fences
  outlier_mask <- valid_data < lower_bound |
    valid_data > upper_bound
  
  # Separate outliers and retained observations
  outliers <- valid_data[outlier_mask]
  cleaned_data <- valid_data[!outlier_mask]
  
  # Recover the original positions of outliers
  outlier_indices <- valid_indices[outlier_mask]
  
  # Prepare a structured statistical summary
  summary_stats <- list(
    Q1 = Q1,
    Q3 = Q3,
    IQR = iqr_value,
    multiplier = multiplier,
    lower_bound = lower_bound,
    upper_bound = upper_bound
  )
  
  # Prepare observation counts
  counts <- list(
    original_count = original_count,
    missing_count = missing_count,
    valid_count = length(valid_data),
    outlier_count = length(outliers),
    retained_count = length(cleaned_data)
  )
  
  # Return the complete result
  return(list(
    cleaned_data = cleaned_data,
    outliers = outliers,
    outlier_indices = outlier_indices,
    lower_bound = lower_bound,
    upper_bound = upper_bound,
    summary = summary_stats,
    counts = counts
  ))
}

# Retain the refined function as the public function and comparison alias.
v2_function <- remove_outliers_iqr

# SECTION 3 — Student-run demonstration and independent check.
# This vector is transcribed from the student-uploaded Phase 5 dataset
# screenshot (P05_S01_Synthetic_Dataset.webp), in original row order.
# All data are synthetic; NA represents the two blank measurements.
screenshot_consumption <- c(
  210, 225, 198, 240, 215, 230, 205, 250, 220, 235,
  190, 245, 260, NA, 200, 218, 228, 242, 15, 255,
  212, 238, NA, 275, 208, 232, 950, 248, 222, 1200
)

run_assignment_demo <- function() {
  # Use the original CSV if available from the project root or submission folder.
  csv_paths <- c(
    file.path("03_Data", "Synthetic_Water_Consumption.csv"),
    file.path("..", "03_Data", "Synthetic_Water_Consumption.csv")
  )
  available <- csv_paths[file.exists(csv_paths)]

  if (length(available) > 0L) {
    water_data <- read.csv(available[1], na.strings = c("", "NA"),
                           stringsAsFactors = FALSE)
    stopifnot("Consumption_L" %in% names(water_data))
    x <- water_data$Consumption_L
    # Verify that the original CSV matches the recorded screenshot values.
    stopifnot(is.numeric(x), isTRUE(all.equal(x, screenshot_consumption)))
    cat("Data source: original project CSV\n")
  } else {
    # The screenshot transcription makes this demonstration self-contained.
    x <- screenshot_consumption
    cat("Data source: recorded Phase 5 screenshot transcription\n")
  }

  # Run both actual versions and display their returned values.
  original_result <- v1_function(x)
  refined_result <- v2_function(x, multiplier = 1.5, na.rm = TRUE)
  cat("\n===== VERSION 1.0 =====\n")
  print(original_result)
  cat("\n===== VERSION 2.0 =====\n")
  print(refined_result)

  # Independently calculate type-7 quartiles and IQR using base R.
  valid <- x[!is.na(x)]
  quartiles <- unname(quantile(valid, c(0.25, 0.75), type = 7))
  cross_iqr <- IQR(valid, type = 7)
  cross_lower <- quartiles[1] - 1.5 * cross_iqr
  cross_upper <- quartiles[2] + 1.5 * cross_iqr

  # Compare the student-run result with independent R values and the
  # previously verified Google Sheets / manual result recorded in evidence.
  checks <- c(
    original_count = length(x) == 30L,
    missing_count = sum(is.na(x)) == 2L,
    retained_count = length(refined_result$cleaned_data) == 25L,
    outliers = isTRUE(all.equal(refined_result$outliers, c(15, 950, 1200))),
    outlier_positions = identical(refined_result$outlier_indices,
                                  c(19L, 27L, 30L)),
    versions_agree = isTRUE(all.equal(original_result$cleaned_data,
                                      refined_result$cleaned_data)) &&
      isTRUE(all.equal(original_result$outliers, refined_result$outliers)),
    q1 = isTRUE(all.equal(refined_result$summary$Q1, quartiles[1])) &&
      isTRUE(all.equal(quartiles[1], 211.5)),
    q3 = isTRUE(all.equal(refined_result$summary$Q3, quartiles[2])) &&
      isTRUE(all.equal(quartiles[2], 245.75)),
    iqr = isTRUE(all.equal(refined_result$summary$IQR, cross_iqr)) &&
      isTRUE(all.equal(cross_iqr, 34.25)),
    lower_fence = isTRUE(all.equal(refined_result$lower_bound, cross_lower)) &&
      isTRUE(all.equal(cross_lower, 160.125)),
    upper_fence = isTRUE(all.equal(refined_result$upper_bound, cross_upper)) &&
      isTRUE(all.equal(cross_upper, 297.125))
  )
  cat("\n===== STUDENT-RUN CONSOLIDATED SCRIPT CHECKS =====\n")
  print(data.frame(Check = names(checks),
                   Status = ifelse(checks, "PASS", "FAIL")),
        row.names = FALSE)
  # Halt if any check fails rather than printing an unsupported PASS.
  stopifnot(all(checks))
  cat("\nConsolidated demonstration: PASS\n")
  invisible(refined_result)
}

# Students execute Source in RStudio to calculate and verify the results.
# The complete 30-test suite remains in the original 04_Function_Testing.R.
assignment_result <- run_assignment_demo()

# Limitations: IQR identifies unusual values, not necessarily errors.
# Preserve original measurements and investigate anomalies before removal.
# End of Assignment 3 consolidated script.
