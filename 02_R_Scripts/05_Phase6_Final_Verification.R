# ============================================================
# CDI COLLEGE - Data Analytics with Capstone
# BDA400 - Data Science Tools and Techniques
# Assignment 3 - Prompting R Functions with AI
# Student: Shoumen Paul
# Project: Detecting Outliers in Infrastructure Asset
#          Measurements Using R and AI
# Script: 05_Phase6_Final_Verification.R
# Phase 6 - Final verification of existing project evidence
#
# Run from the assignment project root:
# source("02_R_Scripts/05_Phase6_Final_Verification.R")
#
# This script uses base R only. It reads existing evidence,
# does NOT rerun 04_Function_Testing.R, change any R functions
# or write/overwrite any existing CSV or documentation file.
# A PASS applies to automated evidence checks, not to manual
# review of AI transcripts or Google Sheets screenshots.
# ============================================================

# SECTION 1: Project paths and verification helpers

verification_dir <- "04_Verification"
documentation_dir <- "06_Documentation"
ai_dir <- file.path(documentation_dir, "AI_Interactions")

if (!dir.exists("02_R_Scripts")) {
  stop(
    "Open the BDA400_Assignment_3 project and run from its root. ",
    "Current directory: ", getwd(), call. = FALSE
  )
}

# Check regular, non-empty files rather than directories.
check_files <- function(paths) {
  info <- file.info(paths)
  exists <- file.exists(paths) & !is.na(info$isdir) & !info$isdir
  nonempty <- exists & !is.na(info$size) & info$size > 0
  data.frame(
    File = basename(paths),
    Exists = exists,
    Size_Bytes = info$size,
    Status = ifelse(nonempty, "PASS", "FAIL"),
    stringsAsFactors = FALSE,
    row.names = NULL
  )
}

# Read CSV files as text to retain IDs, labels and error messages.
# A missing, invalid or unreadable CSV does not terminate other
# checks: it is reported as FAIL.
read_evidence_csv <- function(path) {
  tryCatch(
    read.csv(
      path,
      colClasses = "character",
      check.names = FALSE,
      stringsAsFactors = FALSE,
      na.strings = character(0)
    ),
    error = function(e) {
      cat("Cannot read", path, ":", conditionMessage(e), "\n")
      NULL
    }
  )
}

required_columns <- function(data, cols) {
  is.data.frame(data) &&
    !anyDuplicated(names(data)) &&
    all(cols %in% names(data))
}

pass_count <- function(data) {
  if (!required_columns(data, "Status")) return(NA_integer_)
  sum(data$Status == "PASS", na.rm = TRUE)
}

all_pass <- function(data, n) {
  required_columns(data, "Status") &&
    nrow(data) == n &&
    isTRUE(all(data$Status == "PASS"))
}

# Convert absent or invalid results into an explicit FAIL.
final_verification <- data.frame(
  Verification_Measure = character(),
  Expected = character(),
  Actual = character(),
  Status = character(),
  stringsAsFactors = FALSE
)

add_check <- function(measure, expected, actual, passed) {
  actual_text <- if (length(actual) == 0 || anyNA(actual)) {
    "Unavailable"
  } else {
    paste(actual, collapse = ", ")
  }
  final_verification <<- rbind(
    final_verification,
    data.frame(
      Verification_Measure = measure,
      Expected = as.character(expected),
      Actual = actual_text,
      Status = if (isTRUE(passed)) "PASS" else "FAIL",
      stringsAsFactors = FALSE
    )
  )
}

# SECTION 2: Required R scripts

required_scripts <- file.path("02_R_Scripts", c(
  "01_Original_Function.R",
  "02_Refined_Function.R",
  "03_Synthetic_Data.R",
  "04_Function_Testing.R",
  "05_Phase6_Final_Verification.R"
))

script_verification <- check_files(required_scripts)

cat("\n===== R SCRIPT VERIFICATION =====\n")
print(script_verification, row.names = FALSE)

add_check(
  "Required R scripts present and non-empty", "5/5",
  paste0(sum(script_verification$Status == "PASS"), "/5"),
  all(script_verification$Status == "PASS")
)

# SECTION 3: Verify six CSV exports and their record counts

expected_exports <- c(
  "Phase6_Combined_Test_Log.csv",
  "Phase6_Functional_Test_Log.csv",
  "Phase6_Argument_Validation_Log.csv",
  "Phase6_Version_Comparison.csv",
  "Phase6_Independent_Verification.csv",
  "Phase6_Detected_Outliers.csv"
)
expected_rows <- c(30L, 14L, 16L, 6L, 7L, 3L)
export_paths <- file.path(verification_dir, expected_exports)

export_verification <- check_files(export_paths)
evidence <- lapply(export_paths, read_evidence_csv)
names(evidence) <- expected_exports

actual_rows <- vapply(evidence, function(data) {
  if (is.null(data)) NA_integer_ else nrow(data)
}, integer(1))

export_counts <- data.frame(
  File = expected_exports,
  Expected_Rows = expected_rows,
  Actual_Rows = unname(actual_rows),
  Status = ifelse(
    !is.na(actual_rows) & actual_rows == expected_rows,
    "PASS", "FAIL"
  ),
  row.names = NULL,
  stringsAsFactors = FALSE
)

cat("\n===== CSV EXPORT VERIFICATION =====\n")
print(export_verification, row.names = FALSE)
cat("\n===== CSV RECORD COUNT VERIFICATION =====\n")
print(export_counts, row.names = FALSE)

add_check(
  "CSV exports present and non-empty", "6/6",
  paste0(sum(export_verification$Status == "PASS"), "/6"),
  all(export_verification$Status == "PASS")
)
add_check(
  "CSV export record counts", "6/6",
  paste0(sum(export_counts$Status == "PASS"), "/6"),
  all(export_counts$Status == "PASS")
)

# SECTION 4: Verify automated test logs and their consistency

combined <- evidence[[1L]]
functional <- evidence[[2L]]
argument <- evidence[[3L]]
versions <- evidence[[4L]]
independent <- evidence[[5L]]
outliers <- evidence[[6L]]

test_columns <- c(
  "Test_ID", "Version", "Scenario", "Expected_Result",
  "Actual_Result", "Status"
)
functional_ids <- sprintf("TC%02d", 1:14)
argument_ids <- sprintf("TC%02d", 15:30)
combined_ids <- c(functional_ids, argument_ids)

valid_test_log <- function(data, ids) {
  required_columns(data, test_columns) &&
    nrow(data) == length(ids) &&
    !anyNA(data$Test_ID) &&
    !anyDuplicated(data$Test_ID) &&
    setequal(data$Test_ID, ids) &&
    isTRUE(all(data$Version %in% c("2", "2.0"))) &&
    isTRUE(all(data$Status == "PASS")) &&
    isTRUE(all(nzchar(trimws(data$Scenario)))) &&
    isTRUE(all(nzchar(trimws(data$Expected_Result)))) &&
    isTRUE(all(nzchar(trimws(data$Actual_Result))))
}

functional_pass <- valid_test_log(functional, functional_ids)
argument_pass <- valid_test_log(argument, argument_ids)
combined_pass <- valid_test_log(combined, combined_ids)

add_check("Functional tests TC01-TC14", "14/14 PASS",
          if (is.null(functional)) NA else paste0(pass_count(functional), "/14 PASS"),
          functional_pass)
add_check("Argument tests TC15-TC30", "16/16 PASS",
          if (is.null(argument)) NA else paste0(pass_count(argument), "/16 PASS"),
          argument_pass)
add_check("Combined automated tests TC01-TC30", "30/30 PASS",
          if (is.null(combined)) NA else paste0(pass_count(combined), "/30 PASS"),
          combined_pass)

failed_tests <- if (required_columns(combined, "Status")) {
  sum(combined$Status != "PASS" | is.na(combined$Status))
} else NA_integer_
duplicate_ids <- if (required_columns(combined, "Test_ID")) {
  sum(duplicated(combined$Test_ID))
} else NA_integer_
pass_rate <- if (required_columns(combined, "Status") && nrow(combined) > 0) {
  100 * pass_count(combined) / nrow(combined)
} else NA_real_

add_check("Failed or non-PASS automated tests", "0", failed_tests,
          identical(failed_tests, 0L) && combined_pass)
add_check("Duplicate test IDs", "0", duplicate_ids,
          identical(duplicate_ids, 0L) && combined_pass)
add_check("Automated success rate", "100%",
          if (is.na(pass_rate)) NA else sprintf("%.2f%%", pass_rate),
          isTRUE(pass_rate == 100) && combined_pass)

# Compare exact stored test rows across the independent CSV exports.
normalize_log <- function(data) {
  result <- data[order(data$Test_ID), test_columns, drop = FALSE]
  row.names(result) <- NULL
  result
}
logs_match <- FALSE
if (required_columns(combined, test_columns) &&
    required_columns(functional, test_columns) &&
    required_columns(argument, test_columns)) {
  split_log <- rbind(
    functional[, test_columns, drop = FALSE],
    argument[, test_columns, drop = FALSE]
  )
  logs_match <- identical(normalize_log(combined), normalize_log(split_log))
}
add_check("Combined log matches both separate logs", "Identical",
          if (logs_match) "Identical" else "Different or unavailable",
          logs_match && functional_pass && argument_pass && combined_pass)

# The original TC15-TC30 cases record expected error patterns.
# Check that each saved error message matches its recorded pattern.
error_matches <- rep(FALSE, 16L)
if (required_columns(argument, test_columns) && nrow(argument) == 16L) {
  error_matches <- vapply(seq_len(nrow(argument)), function(i) {
    expected <- argument$Expected_Result[i]
    actual <- argument$Actual_Result[i]
    if (is.na(expected) || is.na(actual) ||
        !startsWith(expected, "Error matching: ")) return(FALSE)
    pattern <- sub("^Error matching: ", "", expected)
    if (!nzchar(pattern)) return(FALSE)
    tryCatch(
      isTRUE(grepl(pattern, actual, ignore.case = TRUE)),
      error = function(e) FALSE
    )
  }, logical(1))
}
add_check("Saved argument error messages match expected patterns", "16/16",
          paste0(sum(error_matches), "/16"), all(error_matches) && argument_pass)

# SECTION 5: Version comparison and independent verification

version_requirements <- c(
  "Cleaned observations identical",
  "Detected outliers identical",
  "Version 1 retained count correct",
  "Version 2 retained count correct",
  "Version 1 outlier count correct",
  "Version 2 outlier count correct"
)
independent_requirements <- c(
  "Lower fence", "Upper fence", "Outlier values",
  "Cleaned observations", "Outlier count",
  "Retained observation count", "Record reconciliation"
)

check_comparison <- function(data, requirements) {
  required_columns(data, c("Requirement", "Passed", "Status")) &&
    nrow(data) == length(requirements) &&
    !anyDuplicated(data$Requirement) &&
    setequal(data$Requirement, requirements) &&
    isTRUE(all(toupper(data$Passed) == "TRUE")) &&
    all_pass(data, length(requirements))
}

version_pass <- check_comparison(versions, version_requirements)
independent_pass <- check_comparison(independent, independent_requirements)

add_check("Version comparison", "6/6 PASS",
          if (is.null(versions)) NA else paste0(pass_count(versions), "/6 PASS"),
          version_pass)
add_check("Independent statistical verification", "7/7 PASS",
          if (is.null(independent)) NA else paste0(pass_count(independent), "/7 PASS"),
          independent_pass)

# SECTION 6: Verify actual detected outlier records

outlier_cols <- c("Observation_ID", "Asset_ID", "Consumption_L")
expected_obs <- c("OBS019", "OBS027", "OBS030")
expected_assets <- c("WM019", "WM027", "WM030")
expected_consumption <- c(15, 950, 1200)
outlier_records_pass <- FALSE
outlier_actual <- "Unavailable or invalid"

if (required_columns(outliers, outlier_cols) &&
    nrow(outliers) == 3L &&
    !anyDuplicated(outliers$Observation_ID) &&
    setequal(outliers$Observation_ID, expected_obs)) {
  ordered <- outliers[match(expected_obs, outliers$Observation_ID), , drop = FALSE]
  measurements <- suppressWarnings(as.numeric(ordered$Consumption_L))
  outlier_actual <- paste(
    paste0(ordered$Observation_ID, "=", ordered$Consumption_L),
    collapse = "; "
  )
  outlier_records_pass <- identical(ordered$Asset_ID, expected_assets) &&
    isTRUE(all.equal(measurements, expected_consumption, tolerance = 1e-8))
}
add_check(
  "Detected outlier IDs, assets and measurements",
  "OBS019=15; OBS027=950; OBS030=1200",
  outlier_actual, outlier_records_pass
)

# SECTION 7: Verify documentation files

ai_files <- c(
  "AI_001_Round1_Seed_Prompt.txt",
  "AI_002_Round2_Refinement.txt",
  "AI_003_Round3_Code_Explanation.txt",
  "AI_004_Phase5_Data_Verification.txt",
  "AI_005_Phase6_Testing_and_Debugging.txt"
)
ai_verification <- check_files(file.path(ai_dir, ai_files))

debugging_verification <- check_files(file.path(
  documentation_dir, "Phase6_Debugging_and_Limitations.md"
))

cat("\n===== AI DOCUMENTATION VERIFICATION =====\n")
print(ai_verification, row.names = FALSE)
cat("\nOverall AI documentation status:",
    if (all(ai_verification$Status == "PASS")) "PASS" else "FAIL", "\n")
cat("\n===== DEBUGGING AND LIMITATIONS DOCUMENTATION =====\n")
print(debugging_verification, row.names = FALSE)

add_check("AI documentation files present and non-empty", "5/5",
          paste0(sum(ai_verification$Status == "PASS"), "/5"),
          all(ai_verification$Status == "PASS"))
add_check("Debugging and limitations document present and non-empty", "PASS",
          debugging_verification$Status,
          all(debugging_verification$Status == "PASS"))

# SECTION 8: Final verification summary
# Automated checks do not verify transcript completeness, student
# authorship, or the content of Google Sheets/screenshot evidence.
# Those require manual review, separately from this automated PASS.

phase6_final_pass <- nrow(final_verification) > 0L &&
  isTRUE(all(final_verification$Status == "PASS"))

cat("\n===== FINAL PHASE 6 VERIFICATION SUMMARY =====\n")
print(final_verification, row.names = FALSE, right = FALSE)

cat("\nAutomated final checks passed:",
    sum(final_verification$Status == "PASS"), "/",
    nrow(final_verification), "\n")

if (!phase6_final_pass) {
  cat("\nFailed verification checks:\n")
  print(final_verification[final_verification$Status != "PASS", ],
        row.names = FALSE)
  cat("\nCorrect the reported files or results and rerun this script.\n")
}

cat("\nPHASE 6 FINAL VERIFICATION:",
    if (phase6_final_pass) "PASS" else "FAIL", "\n")
cat("Manual review of AI documentation and screenshot evidence: REQUIRED\n")
cat("Phase 7 remains subject to explicit student approval.\n")

# End of script
