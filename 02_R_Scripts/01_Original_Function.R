# ============================================================
# AI ASSISTANCE DECLARATION — DRAFT
# ============================================================
# AI tool: ChatGPT
# AI model/version: To be confirmed
# Purpose: Assignment planning and R function development
# Prompts used: To be documented
# Verification methods: Pending practical verification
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
# Script Version: 1.0 - Initial setup
#
# Original Natural-Language Task:
# Develop an R function that identifies and removes
# statistical outliers from a numeric vector of synthetic
# water consumption measurements using the interquartile
# range (IQR) method while handling missing values and
# validating input arguments.
#
# Data Source: Synthetic data only
# Statistical Method: Interquartile Range (IQR)
# Development Environment: RStudio Desktop
# Verification Environment: Google Sheets and base R
#
# ============================================================
# SECTION 1: ORIGINAL AI-GENERATED FUNCTION
# ============================================================
# AI Interaction: Round 1 - Seed Prompt
# Function Version: 1.0
# Status: Original AI-generated draft
# Statistical verification: Pending
# Script Version: 1.0 - Original AI-generated function

remove_outliers_iqr <- function(x) {
  
  if (!is.numeric(x) || !is.null(dim(x))) {
    stop("Input must be a numeric vector.")
  }
  
  x <- x[!is.na(x)]
  
  if (length(x) == 0) {
    stop("Input contains no valid observations.")
  }
  
  Q1 <- quantile(x, 0.25)
  Q3 <- quantile(x, 0.75)
  
  iqr_value <- Q3 - Q1
  
  lower_bound <- Q1 - 1.5 * iqr_value
  upper_bound <- Q3 + 1.5 * iqr_value
  
  outliers <- x[
    x < lower_bound | x > upper_bound
  ]
  
  cleaned_data <- x[
    x >= lower_bound & x <= upper_bound
  ]
  
  return(list(
    cleaned_data = cleaned_data,
    outliers = outliers,
    lower_bound = lower_bound,
    upper_bound = upper_bound
  ))
}
# ============================================================
# SECTION 2: LINE-BY-LINE CODE EXPLANATION
# ============================================================

# To be completed during Phase 4.


# ============================================================
# SECTION 3: SYNTHETIC TEST DATA
# ============================================================

# To be prepared during Phase 5.


# ============================================================
# SECTION 4: TESTING AND DEBUGGING
# ============================================================

# To be completed during Phase 6.


# ============================================================
# SECTION 5: INDEPENDENT VERIFICATION
# ============================================================

# To be completed during Phase 7.


# ============================================================
# SECTION 6: FINAL IMPROVED FUNCTION
# ============================================================

# To be completed during Phase 8.


# ============================================================
# SECTION 7: VERSION HISTORY
# ============================================================

# Version 1.0 - Initial assignment script setup.


# ============================================================
# END OF SCRIPT
# ============================================================