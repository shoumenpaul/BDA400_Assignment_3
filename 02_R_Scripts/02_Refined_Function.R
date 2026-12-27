# ============================================================
# AI ASSISTANCE DECLARATION - DRAFT
# ============================================================
# AI tool: ChatGPT (confirm actual tool)
# AI model/version: Record actual model
# Purpose: Function refinement and code explanation
# AI interactions: Round 2 and Round 3
# Verification methods: Syntax and loading checks
# Statistical verification: Pending
# Final declaration will be completed after testing.
#
# ============================================================
# CDI COLLEGE
# Data Analytics with Capstone
# BDA400 - Data Science Tools and Techniques
# Assignment 3 - Prompting R Functions with AI
# ============================================================
#
# Student: Shoumen Paul
#
# Project:
# Detecting Outliers in Infrastructure Asset Measurements
# Using R and AI
#
# Script Version: 2.0 - Refined AI-generated function
# Original Version: 01_Original_Function.R
# Statistical Method: Interquartile Range (IQR)
# Data Source: Synthetic water consumption measurements
# Development Environment: RStudio Desktop
# Verification Environment: Google Sheets and base R
#
# ============================================================
# SECTION 1: REFINED AI-GENERATED FUNCTION
# ============================================================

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

# ============================================================
# SECTION 2: CODE EXPLANATION
# ============================================================

# Detailed explanation:
# See the Version 2.0 code documentation and
# AI-003 Round 3 interaction record.

# ============================================================
# SECTION 3: VERSION COMPARISON
# ============================================================

# Original Version 1.0 is preserved separately.
# Document actual improvements and limitations.

# ============================================================
# SECTION 4: SYNTHETIC TEST DATA
# ============================================================

# To be completed during Phase 5.

# ============================================================
# SECTION 5: TESTING AND DEBUGGING
# ============================================================

# To be completed during Phase 6.

# ============================================================
# SECTION 6: INDEPENDENT STATISTICAL VERIFICATION
# ============================================================

# Pending Google Sheets and base R verification.

# ============================================================
# SECTION 7: CRITICAL REFLECTION
# ============================================================

# To be completed after practical testing.