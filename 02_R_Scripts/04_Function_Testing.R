# ============================================================
# CDI COLLEGE
# Data Analytics with Capstone
# BDA400 - Data Science Tools and Techniques
# Assignment 3 - Prompting R Functions with AI
#
# Student: Shoumen Paul
#
# Project:
# Detecting Outliers in Infrastructure Asset Measurements
# Using R and AI
#
# Script: 04_Function_Testing.R
# Phase: 6 - Testing, Debugging and Edge-Case Verification
#
# Purpose:
# Test and compare the original and refined AI-generated
# IQR outlier detection functions.
# Functional Testing: 14/14 PASS
# Argument Validation Testing: 16/16 PASS
# Combined Automated Testing: 30/30 PASS
# Version Comparison: 6/6 PASS
# Failed Tests: 0
# Duplicate Test IDs: 0
# Independent Output Verification: 7/7 PASS (previous run)
# CSV Export Verification: 6/6 PASS (previous run)
# Export Record Count Verification: 6/6 PASS (previous run)
# Re-run this complete script to confirm current results.
# ============================================================

# SECTION 1: Load testing environment

# Create separate environments for the two versions

v1_env <- new.env()
v2_env <- new.env()

# Load original Version 1.0

source(
  "02_R_Scripts/01_Original_Function.R",
  local = v1_env
)

# Load refined Version 2.0

source(
  "02_R_Scripts/02_Refined_Function.R",
  local = v2_env
)

# Create convenient function references

v1_function <- v1_env$remove_outliers_iqr
v2_function <- v2_env$remove_outliers_iqr

# Verify both functions

stopifnot(is.function(v1_function))
stopifnot(is.function(v2_function))

# Load synthetic dataset

source("02_R_Scripts/03_Synthetic_Data.R")

# Extract water consumption measurements

water_consumption <- water_data$Consumption_L

# Display function signatures

cat("\nVersion 1.0 arguments:\n")
print(args(v1_function))

cat("\nVersion 2.0 arguments:\n")
print(args(v2_function))

# ============================================================
# SECTION 2: Original Version 1.0 functional testing
# ============================================================

v1_result <- v1_function(water_consumption)

cat("\n===== VERSION 1.0 RESULTS =====\n")

print(v1_result)

cat("\nResult structure:\n")
str(v1_result)

cat("\nNumber of cleaned observations:\n")
print(length(v1_result$cleaned_data))

cat("\nDetected outliers:\n")
print(v1_result$outliers)

cat("\nLower fence:\n")
print(v1_result$lower_bound)

cat("\nUpper fence:\n")
print(v1_result$upper_bound)

# ============================================================
# SECTION 3: Refined Version 2.0 functional testing
# ============================================================

v2_result <- v2_function(
  water_consumption,
  multiplier = 1.5,
  na.rm = TRUE
)

cat("\n===== VERSION 2.0 RESULTS =====\n")

print(v2_result)

cat("\nResult structure:\n")
str(v2_result)

cat("\nReturned components:\n")
print(names(v2_result))

cat("\nCleaned observations:\n")
print(v2_result$cleaned_data)

cat("\nDetected outliers:\n")
print(v2_result$outliers)

cat("\nTesting environment loaded successfully.\n")

# ============================================================
# SECTION 4: Version comparison
# ============================================================

same_numeric <- function(a, b) {
  isTRUE(
    all.equal(
      as.numeric(a),
      as.numeric(b),
      tolerance = 1e-8
    )
  )
}

version_comparison <- data.frame(
  Requirement = c(
    "Cleaned observations identical",
    "Detected outliers identical",
    "Version 1 retained count correct",
    "Version 2 retained count correct",
    "Version 1 outlier count correct",
    "Version 2 outlier count correct"
  ),
  Passed = c(
    same_numeric(
      v1_result$cleaned_data,
      v2_result$cleaned_data
    ),
    same_numeric(
      v1_result$outliers,
      v2_result$outliers
    ),
    length(v1_result$cleaned_data) == 25,
    length(v2_result$cleaned_data) == 25,
    length(v1_result$outliers) == 3,
    length(v2_result$outliers) == 3
  )
)

version_comparison$Status <- ifelse(
  version_comparison$Passed,
  "PASS",
  "FAIL"
)

cat("\n===== VERSION COMPARISON =====\n")

print(
  version_comparison,
  row.names = FALSE
)

# ============================================================
# SECTION 5: Automated testing framework
# ============================================================

test_log <- data.frame(
  Test_ID = character(),
  Version = character(),
  Scenario = character(),
  Expected_Result = character(),
  Actual_Result = character(),
  Status = character(),
  stringsAsFactors = FALSE
)

record_test <- function(
    id, version, scenario,
    expected, actual, passed
) {
  
  test_log <<- rbind(
    test_log,
    data.frame(
      Test_ID = id,
      Version = version,
      Scenario = scenario,
      Expected_Result = expected,
      Actual_Result = actual,
      Status = ifelse(
        isTRUE(passed), "PASS", "FAIL"
      ),
      stringsAsFactors = FALSE
    )
  )
}

format_values <- function(x) {
  
  if (length(x) == 0) {
    return("None")
  }
  
  paste(x, collapse = ", ")
}

run_functional_test <- function(
    id, scenario, x,
    expected_outliers,
    expected_cleaned,
    multiplier = 1.5
) {
  
  expected_text <- paste0(
    "Outliers: ",
    format_values(expected_outliers),
    "; retained: ",
    length(expected_cleaned)
  )
  
  tryCatch({
    
    result <- v2_function(
      x,
      multiplier = multiplier,
      na.rm = TRUE
    )
    
    required_fields <- c(
      "cleaned_data",
      "outliers"
    )
    
    stopifnot(
      all(required_fields %in% names(result))
    )
    
    actual_text <- paste0(
      "Outliers: ",
      format_values(result$outliers),
      "; retained: ",
      length(result$cleaned_data)
    )
    
    passed <- (
      same_numeric(
        result$outliers,
        expected_outliers
      ) &&
        same_numeric(
          result$cleaned_data,
          expected_cleaned
        )
    )
    
    record_test(
      id, "2.0", scenario,
      expected_text,
      actual_text,
      passed
    )
    
  }, error = function(e) {
    
    record_test(
      id, "2.0", scenario,
      expected_text,
      conditionMessage(e),
      FALSE
    )
    
  })
}

# ============================================================
# SECTION 6: Execute functional test cases
# ============================================================

# TC01 - Main synthetic dataset

expected_cleaned <- c(
  210, 225, 198, 240, 215,
  230, 205, 250, 220, 235,
  190, 245, 260, 200, 218,
  228, 242, 255, 212, 238,
  275, 208, 232, 248, 222
)

run_functional_test(
  "TC01",
  "Main synthetic dataset",
  water_consumption,
  c(15, 950, 1200),
  expected_cleaned
)

# TC02 - Normal observations

run_functional_test(
  "TC02",
  "Normal dataset",
  c(10, 11, 12, 13, 14),
  numeric(0),
  c(10, 11, 12, 13, 14)
)

# TC03 - High extreme

run_functional_test(
  "TC03",
  "High extreme",
  c(10, 11, 12, 13, 14, 100),
  100,
  c(10, 11, 12, 13, 14)
)

# TC04 - Low extreme

run_functional_test(
  "TC04",
  "Low extreme",
  c(-100, 10, 11, 12, 13, 14),
  -100,
  c(10, 11, 12, 13, 14)
)

# TC05 - Both extremes

run_functional_test(
  "TC05",
  "Both extremes",
  c(-100, 10, 11, 12, 13, 14, 100),
  c(-100, 100),
  c(10, 11, 12, 13, 14)
)

# TC06 - Missing observations

run_functional_test(
  "TC06",
  "Missing observations",
  c(10, NA, 11, 12, NA, 13, 14),
  numeric(0),
  c(10, 11, 12, 13, 14)
)

# TC07 - Constant dataset

run_functional_test(
  "TC07",
  "Constant dataset",
  rep(20, 6),
  numeric(0),
  rep(20, 6)
)

# TC08 - Zero IQR with an extreme

run_functional_test(
  "TC08",
  "Zero IQR with extreme",
  c(20, 20, 20, 20, 20, 100),
  100,
  rep(20, 5)
)

# TC09 - Exact lower fence

run_functional_test(
  "TC09",
  "Exact lower fence",
  c(-2, 1, 2, 3, 4),
  numeric(0),
  c(-2, 1, 2, 3, 4)
)

# TC10 - Exact upper fence

run_functional_test(
  "TC10",
  "Exact upper fence",
  c(0, 1, 2, 3, 6),
  numeric(0),
  c(0, 1, 2, 3, 6)
)

# TC11 - Custom IQR multiplier

run_functional_test(
  "TC11",
  "Custom multiplier",
  c(10, 11, 12, 13, 14, 100),
  numeric(0),
  c(10, 11, 12, 13, 14, 100),
  multiplier = 40
)

# TC12 - Minimum accepted sample size

run_functional_test(
  "TC12",
  "Exactly four observations",
  c(10, 11, 12, 13),
  numeric(0),
  c(10, 11, 12, 13)
)

# TC13 - Decimal measurements

run_functional_test(
  "TC13",
  "Decimal measurements",
  c(10.5, 11.5, 12.5, 13.5, 14.5, 100.5),
  100.5,
  c(10.5, 11.5, 12.5, 13.5, 14.5)
)

# TC14 - Preserve original order

run_functional_test(
  "TC14",
  "Unsorted observations",
  c(13, 100, 10, 14, 11, 12),
  100,
  c(13, 10, 14, 11, 12)
)

cat("\n===== FUNCTIONAL TEST RESULTS =====\n")

print(
  test_log[, c(
    "Test_ID",
    "Scenario",
    "Status"
  )],
  row.names = FALSE
)

# ============================================================
# SECTION 7: Automated argument validation testing
# ============================================================

# Preserve functional testing baseline

functional_test_log <- test_log

# Helper function for expected-error testing

run_error_test <- function(
    id,
    scenario,
    expression,
    expected_pattern = NULL
) {
  
  expected_text <- if (is.null(expected_pattern)) {
    "An informative validation error"
  } else {
    paste("Error matching:", expected_pattern)
  }
  
  actual_result <- tryCatch({
    
    force(expression)
    
    list(
      error_occurred = FALSE,
      message = "No error generated"
    )
    
  }, error = function(e) {
    
    list(
      error_occurred = TRUE,
      message = conditionMessage(e)
    )
    
  })
  
  passed <- actual_result$error_occurred
  
  if (passed && !is.null(expected_pattern)) {
    
    passed <- grepl(
      expected_pattern,
      actual_result$message,
      ignore.case = TRUE
    )
    
  }
  
  record_test(
    id,
    "2.0",
    scenario,
    expected_text,
    actual_result$message,
    passed
  )
  
}
# ============================================================
# SECTION 7 CONTINUED: Execute argument validation tests
# ============================================================

# TC15 - Character input
run_error_test(
  "TC15",
  "Non-numeric input",
  v2_function(c("A", "B", "C", "D")),
  "numeric vector"
)

# TC16 - Empty numeric vector
run_error_test(
  "TC16",
  "Empty numeric vector",
  v2_function(numeric(0)),
  "at least four"
)

# TC17 - Insufficient observations
run_error_test(
  "TC17",
  "Fewer than four observations",
  v2_function(c(10, 20, 30)),
  "at least four"
)

# TC18 - All observations missing
run_error_test(
  "TC18",
  "All observations missing",
  v2_function(rep(NA_real_, 5)),
  "at least four"
)

# TC19 - Positive infinity
run_error_test(
  "TC19",
  "Positive infinity",
  v2_function(c(10, 20, 30, 40, Inf)),
  "infinite"
)

# TC20 - Negative infinity
run_error_test(
  "TC20",
  "Negative infinity",
  v2_function(c(10, 20, 30, 40, -Inf)),
  "infinite"
)

# TC21 - Zero multiplier
run_error_test(
  "TC21",
  "Zero multiplier",
  v2_function(c(10, 20, 30, 40), multiplier = 0),
  "positive finite"
)

# TC22 - Negative multiplier
run_error_test(
  "TC22",
  "Negative multiplier",
  v2_function(c(10, 20, 30, 40), multiplier = -1),
  "positive finite"
)

# TC23 - Character multiplier
run_error_test(
  "TC23",
  "Non-numeric multiplier",
  v2_function(c(10, 20, 30, 40), multiplier = "A"),
  "positive finite"
)

# TC24 - Multiple multiplier values
run_error_test(
  "TC24",
  "Multiple multiplier values",
  v2_function(c(10, 20, 30, 40), multiplier = c(1, 2)),
  "positive finite"
)

# TC25 - Missing multiplier
run_error_test(
  "TC25",
  "Missing multiplier",
  v2_function(c(10, 20, 30, 40), multiplier = NA_real_),
  "positive finite"
)

# TC26 - Infinite multiplier
run_error_test(
  "TC26",
  "Infinite multiplier",
  v2_function(c(10, 20, 30, 40), multiplier = Inf),
  "positive finite"
)

# TC27 - Invalid na.rm argument
run_error_test(
  "TC27",
  "Invalid na.rm argument",
  v2_function(c(10, 20, 30, 40), na.rm = "Yes"),
  "TRUE or FALSE"
)

# TC28 - Missing na.rm argument value
run_error_test(
  "TC28",
  "Missing na.rm value",
  v2_function(c(10, 20, 30, 40), na.rm = NA),
  "TRUE or FALSE"
)

# TC29 - Missing values with na.rm disabled
run_error_test(
  "TC29",
  "Missing values with na.rm FALSE",
  v2_function(c(10, 20, NA, 30, 40), na.rm = FALSE),
  "missing values"
)

# TC30 - Matrix input
run_error_test(
  "TC30",
  "Matrix instead of vector",
  v2_function(matrix(1:6, nrow = 2)),
  "numeric vector"
)

# Extract argument validation results

argument_test_log <- test_log[
  !test_log$Test_ID %in% functional_test_log$Test_ID,
]

# Display argument validation results

cat("\n===== ARGUMENT VALIDATION RESULTS =====\n")

print(
  argument_test_log[, c(
    "Test_ID",
    "Scenario",
    "Status"
  )],
  row.names = FALSE
)

cat("\nArgument validation tests:",
    nrow(argument_test_log), "\n")

cat("Passed:",
    sum(argument_test_log$Status == "PASS"), "\n")

cat("Failed:",
    sum(argument_test_log$Status == "FAIL"), "\n")

cat("Overall argument validation:",
    ifelse(
      nrow(argument_test_log) == 16 &&
        all(argument_test_log$Status == "PASS"),
      "PASS",
      "FAIL"
    ),
    "\n")

# ============================================================
# SECTION 8: Combined automated test verification
# ============================================================

overall_testing_pass <- (
  nrow(test_log) == 30 &&
    nrow(functional_test_log) == 14 &&
    nrow(argument_test_log) == 16 &&
    all(test_log$Status == "PASS") &&
    !anyDuplicated(test_log$Test_ID) &&
    nrow(version_comparison) == 6 &&
    all(version_comparison$Passed)
)

cat("\n===== COMBINED TEST VERIFICATION =====\n")

cat("Total tests:", nrow(test_log), "\n")

cat("Functional tests:",
    nrow(functional_test_log), "\n")

cat("Argument validation tests:",
    nrow(argument_test_log), "\n")

cat("Passed:",
    sum(test_log$Status == "PASS"), "\n")

cat("Failed:",
    sum(test_log$Status == "FAIL"), "\n")

cat("Duplicate test IDs:",
    sum(duplicated(test_log$Test_ID)), "\n")

cat("Version comparison checks:",
    sum(version_comparison$Passed),
    "/", nrow(version_comparison), "\n")

cat("Overall testing status:",
    ifelse(overall_testing_pass, "PASS", "FAIL"),
    "\n")
# ============================================================
# SECTION 9: Independent statistical verification
# ============================================================

# Extract valid observations independently

independent_valid <- water_consumption[
  !is.na(water_consumption)
]

# Calculate quartiles using base R

independent_q1 <- unname(
  quantile(independent_valid, 0.25, type = 7)
)

independent_q3 <- unname(
  quantile(independent_valid, 0.75, type = 7)
)

# Calculate IQR and statistical fences

independent_iqr <- independent_q3 - independent_q1

independent_lower <- independent_q1 -
  1.5 * independent_iqr

independent_upper <- independent_q3 +
  1.5 * independent_iqr

# Independently identify outliers

independent_outliers <- independent_valid[
  independent_valid < independent_lower |
    independent_valid > independent_upper
]

# Independently identify retained observations

independent_cleaned <- independent_valid[
  independent_valid >= independent_lower &
    independent_valid <= independent_upper
]

# Identify original observation positions

independent_outlier_indices <- which(
  !is.na(water_consumption) &
    (
      water_consumption < independent_lower |
        water_consumption > independent_upper
    )
)

# Compare independent results with Version 2.0

independent_verification <- data.frame(
  Requirement = c(
    "Lower fence",
    "Upper fence",
    "Outlier values",
    "Cleaned observations",
    "Outlier count",
    "Retained observation count",
    "Record reconciliation"
  ),
  Passed = c(
    same_numeric(
      v2_result$lower_bound,
      independent_lower
    ),
    same_numeric(
      v2_result$upper_bound,
      independent_upper
    ),
    same_numeric(
      v2_result$outliers,
      independent_outliers
    ),
    same_numeric(
      v2_result$cleaned_data,
      independent_cleaned
    ),
    length(v2_result$outliers) == 3,
    length(v2_result$cleaned_data) == 25,
    length(water_consumption) ==
      sum(is.na(water_consumption)) +
      length(v2_result$outliers) +
      length(v2_result$cleaned_data)
  )
)

independent_verification$Status <- ifelse(
  independent_verification$Passed,
  "PASS",
  "FAIL"
)

cat("\n===== INDEPENDENT STATISTICAL VERIFICATION =====\n")

print(
  independent_verification,
  row.names = FALSE
)

cat("\nIndependent Q1:", independent_q1, "\n")
cat("Independent Q3:", independent_q3, "\n")
cat("Independent IQR:", independent_iqr, "\n")
cat("Independent lower fence:", independent_lower, "\n")
cat("Independent upper fence:", independent_upper, "\n")

cat("\nIndependent outliers:\n")
print(independent_outliers)

cat("\nOriginal outlier positions:\n")
print(independent_outlier_indices)

cat("\nIdentified outlier records:\n")

print(
  water_data[independent_outlier_indices, ],
  row.names = FALSE
)

cat("\nOverall independent verification:",
    ifelse(
      all(independent_verification$Passed),
      "PASS",
      "FAIL"
    ),
    "\n")
# ============================================================
# SECTION 10: Export verification evidence
# ============================================================

dir.create(
  "04_Verification",
  showWarnings = FALSE,
  recursive = TRUE
)

# Export combined automated test log

write.csv(
  test_log,
  "04_Verification/Phase6_Combined_Test_Log.csv",
  row.names = FALSE
)

# Export functional test results

write.csv(
  functional_test_log,
  "04_Verification/Phase6_Functional_Test_Log.csv",
  row.names = FALSE
)

# Export argument validation results

write.csv(
  argument_test_log,
  "04_Verification/Phase6_Argument_Validation_Log.csv",
  row.names = FALSE
)

# Export version comparison

write.csv(
  version_comparison,
  "04_Verification/Phase6_Version_Comparison.csv",
  row.names = FALSE
)

# Export independent statistical verification

write.csv(
  independent_verification,
  "04_Verification/Phase6_Independent_Verification.csv",
  row.names = FALSE
)

# Export identified outlier records

write.csv(
  water_data[independent_outlier_indices, ],
  "04_Verification/Phase6_Detected_Outliers.csv",
  row.names = FALSE
)

# Verify exported files

expected_exports <- c(
  "Phase6_Combined_Test_Log.csv",
  "Phase6_Functional_Test_Log.csv",
  "Phase6_Argument_Validation_Log.csv",
  "Phase6_Version_Comparison.csv",
  "Phase6_Independent_Verification.csv",
  "Phase6_Detected_Outliers.csv"
)

export_verification <- data.frame(
  File = expected_exports,
  Exists = file.exists(
    file.path("04_Verification", expected_exports)
  )
)

export_verification$Status <- ifelse(
  export_verification$Exists,
  "PASS",
  "FAIL"
)

cat("\n===== CSV EXPORT VERIFICATION =====\n")

print(
  export_verification,
  row.names = FALSE
)

cat("\nOverall CSV export status:",
    ifelse(all(export_verification$Exists), "PASS", "FAIL"),
    "\n")

# Verify exported record counts
export_counts <- data.frame(
  File = expected_exports,
  Expected_Rows = c(30, 14, 16, 6, 7, 3),
  Actual_Rows = vapply(
    file.path("04_Verification", expected_exports),
    function(path) {
      tryCatch(nrow(read.csv(path)), error = function(e) NA_integer_)
    },
    integer(1)
  )
)

export_counts$Status <- ifelse(
  !is.na(export_counts$Actual_Rows) &
    export_counts$Expected_Rows == export_counts$Actual_Rows,
  "PASS", "FAIL"
)

cat("\n===== EXPORT RECORD COUNT VERIFICATION =====\n")
print(export_counts, row.names = FALSE)
cat("\nExport record count verification:",
    ifelse(all(export_counts$Status == "PASS"), "PASS", "FAIL"),
    "\n")

# SECTION 11: Final technical verification
phase6_technical_pass <- (
  overall_testing_pass &&
  all(independent_verification$Passed) &&
  all(export_verification$Exists) &&
  all(export_counts$Status == "PASS")
)

cat("\n===== PHASE 6 TECHNICAL VERIFICATION =====\n")
cat("Overall technical status:",
    ifelse(phase6_technical_pass, "PASS", "FAIL"),
    "\n")
