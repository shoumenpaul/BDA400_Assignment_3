# CDI College | BDA400 Assignment 3 | Shoumen Paul
# Phase 8 - Integration and Professional Documentation
# AI assistance: ChatGPT drafted this verification script. Student must
# execute and verify it; see AI_007_Phase8_Project_Integration.txt.
# Run from root: source("02_R_Scripts/07_Phase8_Project_Verification.R")
# Base R. Creates only the Phase 8 results CSV and screenshot index.
# Does NOT source earlier scripts or alter earlier evidence.

if (!dir.exists("02_R_Scripts")) {
  stop("Open the assignment project root. Current directory: ", getwd(),
       call. = FALSE)
}

cat("\n===== PHASE 8 PROJECT INTEGRATION VERIFICATION =====\n")
cat("Project root:", getwd(), "\n")

# Helpers ----------------------------------------------------------------
nonempty_file <- function(p) {
  i <- file.info(p)
  file.exists(p) & !is.na(i$isdir) & !i$isdir &
    !is.na(i$size) & i$size > 0
}

read_csv <- function(p) {
  if (!isTRUE(nonempty_file(p))) {
    cat("Missing or empty CSV:", p, "\n")
    return(NULL)
  }
  tryCatch({
    d <- read.csv(p, stringsAsFactors = FALSE, check.names = FALSE,
                  colClasses = "character", na.strings = character(0),
                  fileEncoding = "UTF-8-BOM", fill = FALSE)
    if (anyDuplicated(names(d))) stop("Duplicate CSV headers.")
    d
  }, error = function(e) {
    cat("Cannot read", p, ":", conditionMessage(e), "\n")
    NULL
  })
}

read_text <- function(p) {
  if (!isTRUE(nonempty_file(p))) return(character())
  tryCatch({
    x <- readLines(p, encoding = "UTF-8", warn = FALSE)
    if (length(x)) x[1L] <- sub("^\ufeff", "", x[1L])
    if (anyNA(x) || !all(validUTF8(x))) return(character())
    x
  }, error = function(e) {
    cat("Cannot read", p, ":", conditionMessage(e), "\n")
    character()
  })
}

has_cols <- function(d, cols) {
  is.data.frame(d) && !anyDuplicated(names(d)) && all(cols %in% names(d))
}

all_pass <- function(d, n) {
  if (!has_cols(d, "Status") || nrow(d) != n ||
      !isTRUE(all(d$Status == "PASS"))) return(FALSE)
  if ("Passed" %in% names(d) &&
      !isTRUE(all(toupper(trimws(d$Passed)) == "TRUE"))) return(FALSE)
  TRUE
}

# Write only a generated output, then compare EVERY saved field with
# the in-memory records. A correctly saved FAIL is valid CSV content.
write_and_verify <- function(d, path) {
  if (!dir.exists(dirname(path))) {
    cat("Output folder missing:", dirname(path), "\n")
    return(FALSE)
  }
  tmp <- tempfile("phase8_", tmpdir = dirname(path), fileext = ".csv")
  on.exit(unlink(tmp), add = TRUE)
  tryCatch({
    write.csv(d, tmp, row.names = FALSE, fileEncoding = "UTF-8")
    if (!isTRUE(file.copy(tmp, path, overwrite = TRUE))) {
      stop("Cannot save file; close Excel and check folder permissions.")
    }
    saved <- read_csv(path)
    if (is.null(saved) || !identical(names(saved), names(d)) ||
        nrow(saved) != nrow(d)) stop("CSV read-back shape differs.")
    same <- vapply(names(d), function(nm) {
      identical(saved[[nm]], as.character(d[[nm]]))
    }, logical(1))
    if (!all(same)) stop("CSV read-back differs from in-memory content.")
    TRUE
  }, error = function(e) {
    cat("CSV export diagnostic:", path, "-", conditionMessage(e), "\n")
    FALSE
  })
}

# 1. Required directories -------------------------------------------------
folders <- c("01_Instructions", "02_R_Scripts", "03_Data",
             "04_Verification", "05_Evidence", "06_Documentation",
             "07_Final_Submission")
folder_ok <- all(dir.exists(folders))
cat("\nRequired folders:\n")
print(data.frame(Folder = folders, Exists = dir.exists(folders)),
      row.names = FALSE)

# 2. Required R scripts: parse but never source earlier files --------------
scripts <- file.path("02_R_Scripts", c(
  "01_Original_Function.R", "02_Refined_Function.R",
  "03_Synthetic_Data.R", "04_Function_Testing.R",
  "05_Phase6_Final_Verification.R", "06_Phase7_Documentation_Verification.R",
  "07_Phase8_Project_Verification.R"))
script_messages <- vapply(scripts, function(p) {
  if (!isTRUE(nonempty_file(p))) return("Missing or empty file")
  tryCatch({
    parse(file = p, encoding = "UTF-8")
    "PASS"
  }, error = function(e) conditionMessage(e))
}, character(1))
script_ok <- all(script_messages == "PASS")
cat("\nR script presence and syntax:\n")
print(data.frame(File = scripts, Status = unname(script_messages)),
      row.names = FALSE)

# 3. Original dataset structure -------------------------------------------
data_path <- "03_Data/Synthetic_Water_Consumption.csv"
water <- read_csv(data_path)
data_cols <- c("Observation_ID", "Asset_ID", "Consumption_L", "Scenario")
dataset_ok <- FALSE
x <- numeric()
if (has_cols(water, data_cols) && nrow(water) == 30L &&
    ncol(water) == length(data_cols)) {
  raw <- trimws(water$Consumption_L)
  missing <- is.na(raw) | raw %in% c("", "NA", "NaN")
  x <- suppressWarnings(as.numeric(raw))
  x[missing] <- NA_real_
  dataset_ok <- isTRUE(all(missing | is.finite(x))) &&
    identical(sort(water$Observation_ID), sprintf("OBS%03d", 1:30)) &&
    isTRUE(all(nzchar(trimws(water$Asset_ID)))) &&
    !anyNA(water$Asset_ID) &&
    isTRUE(all(nzchar(trimws(water$Scenario)))) && !anyNA(water$Scenario)
}
cat("\nSynthetic dataset structure:", if (dataset_ok) "PASS" else "FAIL", "\n")

# 4. Combined automated log and corresponding split logs -------------------
vdir <- "04_Verification"
read_evidence <- function(nm) read_csv(file.path(vdir, nm))
combined <- read_evidence("Phase6_Combined_Test_Log.csv")
functional <- read_evidence("Phase6_Functional_Test_Log.csv")
argument <- read_evidence("Phase6_Argument_Validation_Log.csv")
test_cols <- c("Test_ID", "Version", "Scenario", "Expected_Result",
               "Actual_Result", "Status")
valid_tests <- function(d, ids) {
  has_cols(d, test_cols) && all_pass(d, length(ids)) &&
    !anyNA(d$Test_ID) && !anyDuplicated(d$Test_ID) &&
    setequal(d$Test_ID, ids) &&
    isTRUE(all(d$Version %in% c("2", "2.0"))) &&
    isTRUE(all(nzchar(trimws(d$Scenario)))) &&
    isTRUE(all(nzchar(trimws(d$Expected_Result)))) &&
    isTRUE(all(nzchar(trimws(d$Actual_Result))))
}
normalize_log <- function(d) {
  a <- d[order(d$Test_ID), test_cols, drop = FALSE]
  row.names(a) <- NULL
  a
}
combined_ok <- valid_tests(combined, sprintf("TC%02d", 1:30)) &&
  valid_tests(functional, sprintf("TC%02d", 1:14)) &&
  valid_tests(argument, sprintf("TC%02d", 15:30))
if (combined_ok) {
  split_logs <- rbind(functional[, test_cols], argument[, test_cols])
  combined_ok <- identical(normalize_log(combined), normalize_log(split_logs))
}
cat("\nCombined and split test log agreement:",
    if (combined_ok) "PASS" else "FAIL", "\n")

# 5. Phase 6 summary and version/independent logs -------------------------
phase6_names <- c(
  "Required R scripts present and non-empty",
  "CSV exports present and non-empty", "CSV export record counts",
  "Functional tests TC01-TC14", "Argument tests TC15-TC30",
  "Combined automated tests TC01-TC30", "Failed or non-PASS automated tests",
  "Duplicate test IDs", "Automated success rate",
  "Combined log matches both separate logs",
  "Saved argument error messages match expected patterns",
  "Version comparison", "Independent statistical verification",
  "Detected outlier IDs, assets and measurements",
  "AI documentation files present and non-empty",
  "Debugging and limitations document present and non-empty")
version_names <- c("Cleaned observations identical", "Detected outliers identical",
                   "Version 1 retained count correct", "Version 2 retained count correct",
                   "Version 1 outlier count correct", "Version 2 outlier count correct")
independent_names <- c("Lower fence", "Upper fence", "Outlier values",
                       "Cleaned observations", "Outlier count",
                       "Retained observation count", "Record reconciliation")
valid_named_log <- function(d, name_col, expected) {
  has_cols(d, c(name_col, "Status")) && all_pass(d, length(expected)) &&
    !anyDuplicated(d[[name_col]]) && setequal(d[[name_col]], expected)
}
p6 <- read_evidence("Phase6_Final_Verification_Summary.csv")
vc <- read_evidence("Phase6_Version_Comparison.csv")
ic <- read_evidence("Phase6_Independent_Verification.csv")
phase6_ok <- has_cols(p6, c("Expected", "Actual")) &&
  valid_named_log(p6, "Verification_Measure", phase6_names) &&
  has_cols(vc, "Passed") && valid_named_log(vc, "Requirement", version_names) &&
  has_cols(ic, "Passed") && valid_named_log(ic, "Requirement", independent_names)

# 6. Phase 7 summary ------------------------------------------------------
phase7_names <- c("Required documentation files exist",
                  "Required documentation files non-empty",
                  "Results interpretation content", "Critical evaluation content",
                  "Student reflection content", "AI assistance declaration content",
                  "AI-006 interaction record content", "No specified unresolved placeholders",
                  "Supporting Phase 6 evidence present")
p7 <- read_evidence("Phase7_Documentation_Verification.csv")
phase7_ok <- has_cols(p7, "Passed") &&
  valid_named_log(p7, "Verification_Measure", phase7_names)
cat("Phase 6 final evidence:", if (phase6_ok) "PASS" else "FAIL", "\n")
cat("Phase 7 final evidence:", if (phase7_ok) "PASS" else "FAIL", "\n")

# 7-8. README and reproduction guide --------------------------------------
# Flexible literal matching; avoid fixed=TRUE with ignore.case=TRUE.
has_topic <- function(lines, terms) {
  any(vapply(terms, function(term) {
    any(grepl(tolower(term), tolower(lines), fixed = TRUE), na.rm = TRUE)
  }, logical(1)))
}
check_doc <- function(path, topics) {
  lines <- read_text(path)
  if (!length(lines) || !any(nzchar(trimws(lines)))) {
    cat("Missing or unreadable document:", path, "\n")
    return(FALSE)
  }
  ok <- vapply(topics, function(terms) has_topic(lines, terms), logical(1))
  if (!all(ok)) {
    cat("Missing documentation topics in", path, ":",
        paste(names(topics)[!ok], collapse = ", "), "\n")
  }
  all(ok)
}
readme_ok <- check_doc("README.md", list(
  Overview = c("project overview", "overview"),
  Objectives = c("objectives", "purpose"),
  Dataset = c("synthetic water consumption", "synthetic water"),
  Method = c("interquartile range", "IQR"),
  Function = "remove_outliers_iqr",
  Testing = c("30/30", "30 automated tests"),
  Limitations = "limitations",
  AI = c("AI assistance declaration", "AI assistance"),
  Structure = c("folder structure", "project structure"),
  Reproduction = "Project_Reproduction_Guide.md",
  Integration = "07_Phase8_Project_Verification.R"))
guide_ok <- check_doc("06_Documentation/Project_Reproduction_Guide.md", list(
  Purpose = "purpose", Software = "requirements",
  Root = c("getwd()", "working directory"),
  Data = "03_Data/Synthetic_Water_Consumption.csv",
  Original = "01_Original_Function.R", Refined = "02_Refined_Function.R",
  Statistics = c("quantile", "independent statistical"),
  Testing = "04_Function_Testing.R", Phase6 = "05_Phase6_Final_Verification.R",
  Phase7 = "06_Phase7_Documentation_Verification.R",
  Phase8 = "07_Phase8_Project_Verification.R",
  Export = "Phase8_Project_Verification.csv",
  Evidence = "Project_Evidence_Index.csv",
  Review = "manual review"))
cat("\nREADME:", if (readme_ok) "PASS" else "FAIL", "\n")
cat("Reproduction guide:", if (guide_ok) "PASS" else "FAIL", "\n")

# 9. Technical and Phase 7 documentation ---------------------------------
doc_paths <- file.path("06_Documentation", c(
  "Version_2.0_Code_Explanation.md", "Phase6_Debugging_and_Limitations.md",
  "Phase7_Results_Interpretation.md", "Phase7_Critical_Evaluation.md",
  "Phase7_Student_Reflection.md", "AI_Assistance_Declaration.md"))
doc_ok <- vapply(doc_paths, function(p) {
  z <- read_text(p)
  length(z) > 0L && any(nzchar(trimws(z)))
}, logical(1))
technical_ok <- all(doc_ok)
cat("\nTechnical and supporting documents:\n")
print(data.frame(File = doc_paths, Readable = unname(doc_ok)), row.names = FALSE)

# 10. Generate actual screenshot evidence index ---------------------------
# Store project-relative paths; do not invent missing evidence.
# Accept PNG/JPG/JPEG/WEBP and common filename suffixes.
image_paths <- if (dir.exists("05_Evidence")) {
  sort(list.files("05_Evidence", recursive = TRUE, full.names = TRUE,
                  pattern = "\\.(png|jpe?g|webp)$", ignore.case = TRUE))
} else character()
image_paths <- image_paths[nonempty_file(image_paths)]
image_paths <- gsub("\\\\", "/", image_paths)
image_names <- basename(image_paths)
prefix <- grepl("^P0[2-8][_-]S[0-9]{2}", image_names, ignore.case = TRUE)
evidence_ids <- rep("Unclassified", length(image_paths))
evidence_ids[prefix] <- toupper(sub("^(P0[2-8])[_-](S[0-9]{2}).*$",
                                     "\\1_\\2", image_names[prefix],
                                     ignore.case = TRUE))
phase <- ifelse(prefix, substr(evidence_ids, 2, 3), "Unknown")
index <- data.frame(Evidence_ID = evidence_ids, Phase = phase,
                    File_Name = image_names, Relative_Path = image_paths,
                    Size_Bytes = if (length(image_paths)) {
                      format(file.info(image_paths)$size, scientific = FALSE, trim = TRUE)
                    } else character(),
                    stringsAsFactors = FALSE)
index_path <- "06_Documentation/Project_Evidence_Index.csv"
index_export_ok <- write_and_verify(index, index_path)
# All approved Phase 2-5 and 7 numbered screenshots plus selected key
# Phase 6 screenshots are checked. All remaining screenshots and visual
# content require manual review, including Phase 8 captures after execution.
required_ids <- c(sprintf("P02_S%02d", 1:5), sprintf("P03_S%02d", 1:4),
                  sprintf("P04_S%02d", 1:5), sprintf("P05_S%02d", 1:9),
                  sprintf("P06_S%02d", c(5:19)), sprintf("P07_S%02d", 1:8))
absent_ids <- setdiff(required_ids, evidence_ids)
index_ok <- nrow(index) > 0L && index_export_ok &&
  !anyDuplicated(index$Relative_Path) && !length(absent_ids) &&
  all(nonempty_file(index$Relative_Path))
cat("\nActual screenshot files indexed:", nrow(index), "\n")
cat("Evidence index CSV export:", if (index_export_ok) "PASS" else "FAIL", "\n")
if (length(absent_ids)) {
  cat("Missing required screenshot IDs:", paste(absent_ids, collapse = ", "), "\n")
  cat("Review spelling, file extensions, location, or actual missing evidence.\n")
}
cat("Review content, duplicates and unclassified images manually.\n")

# 11. AI interaction records ----------------------------------------------
ai_paths <- file.path("06_Documentation/AI_Interactions", c(
  "AI_001_Round1_Seed_Prompt.txt", "AI_002_Round2_Refinement.txt",
  "AI_003_Round3_Code_Explanation.txt", "AI_004_Phase5_Data_Verification.txt",
  "AI_005_Phase6_Testing_and_Debugging.txt",
  "AI_006_Phase7_Results_and_Reflection.txt",
  "AI_007_Phase8_Project_Integration.txt"))
ai_readable <- vapply(ai_paths, function(p) {
  z <- read_text(p)
  length(z) > 0L && any(nzchar(trimws(z)))
}, logical(1))
ai_ok <- all(ai_readable) && check_doc(ai_paths[7L], list(
  Identifier = "AI-007", Prompt = "exact prompt", Response = "key AI response",
  Verification = "verification", Human = "human contribution"))
cat("\nAI interaction records:\n")
print(data.frame(File = basename(ai_paths), Readable = unname(ai_readable)),
      row.names = FALSE)
cat("Confirm actual model labels, timestamps, prompts and personal review manually.\n")

# 12. Student-run independent reconciliation ------------------------------
# Expected values here were taken from approved Phase 6/7 evidence.
# The student executes the actual calculations in RStudio.
outlier_export <- read_evidence("Phase6_Detected_Outliers.csv")
reconciliation_ok <- FALSE
near <- function(a, b) {
  isTRUE(all.equal(as.numeric(a), as.numeric(b),
                   tolerance = 1e-8, check.attributes = FALSE))
}
if (dataset_ok && sum(!is.na(x)) >= 4L) {
  valid <- !is.na(x)
  q <- quantile(x[valid], c(0.25, 0.75), type = 7, names = FALSE)
  iqr <- q[2] - q[1]
  lower <- q[1] - 1.5 * iqr
  upper <- q[2] + 1.5 * iqr
  flag <- rep(FALSE, length(x))
  flag[valid] <- x[valid] < lower | x[valid] > upper
  observed <- water[flag, c("Observation_ID", "Asset_ID", "Consumption_L"),
                    drop = FALSE]
  ids <- c("OBS019", "OBS027", "OBS030")
  assets <- c("WM019", "WM027", "WM030")
  values <- c(15, 950, 1200)
  verify_outliers <- function(d) {
    cols <- c("Observation_ID", "Asset_ID", "Consumption_L")
    if (!has_cols(d, cols) || nrow(d) != 3L ||
        anyDuplicated(d$Observation_ID) || !setequal(d$Observation_ID, ids)) {
      return(FALSE)
    }
    a <- d[match(ids, d$Observation_ID), , drop = FALSE]
    identical(a$Asset_ID, assets) &&
      near(suppressWarnings(as.numeric(a$Consumption_L)), values)
  }
  counts <- c(length(x), sum(!valid), sum(valid), sum(flag), sum(valid & !flag))
  stats <- c(q[1], q[2], iqr, lower, upper)
  reconciliation_ok <- near(counts, c(30, 2, 28, 3, 25)) &&
    near(stats, c(211.5, 245.75, 34.25, 160.125, 297.125)) &&
    setequal(water$Observation_ID[!valid], c("OBS014", "OBS023")) &&
    verify_outliers(observed) && verify_outliers(outlier_export)
  cat("\nDataset reconciliation (actual student-run results):\n")
  print(data.frame(Measure = c("Original", "Missing", "Valid", "Outliers", "Retained"),
                   Actual = counts, Expected = c(30, 2, 28, 3, 25)), row.names = FALSE)
  print(data.frame(Measure = c("Q1", "Q3", "IQR", "Lower fence", "Upper fence"),
                   Actual = stats, Expected = c(211.5, 245.75, 34.25, 160.125, 297.125)),
        row.names = FALSE)
  print(observed, row.names = FALSE)
} else {
  cat("\nDataset reconciliation unavailable: invalid or incomplete input.\n")
}

# Actual twelve-check results and separate CSV integrity -------------------
phase8_verification <- data.frame(
  Verification_Measure = c(
    "Required project folders", "Required R scripts",
    "Synthetic dataset structure", "Combined automated test log",
    "Phase 6 final verification", "Phase 7 documentation verification",
    "Project README", "Project reproduction guide",
    "Technical documentation", "Project evidence index",
    "AI interaction records", "Dataset reconciliation"),
  Passed = c(folder_ok, script_ok, dataset_ok, combined_ok, phase6_ok,
             phase7_ok, readme_ok, guide_ok, technical_ok, index_ok,
             ai_ok, reconciliation_ok),
  stringsAsFactors = FALSE)
phase8_verification$Passed <- !is.na(phase8_verification$Passed) &
  phase8_verification$Passed
phase8_verification$Status <- ifelse(phase8_verification$Passed, "PASS", "FAIL")
output_path <- file.path(vdir, "Phase8_Project_Verification.csv")
export_ok <- write_and_verify(phase8_verification, output_path)
phase8_pass <- all(phase8_verification$Passed) && export_ok && index_export_ok

cat("\n===== PHASE 8 VERIFICATION SUMMARY =====\n")
print(phase8_verification, row.names = FALSE)
cat("\nTotal verification checks:", nrow(phase8_verification), "\n")
cat("Passed:", sum(phase8_verification$Passed), "\n")
cat("Failed:", sum(!phase8_verification$Passed), "\n")
cat("Evidence index CSV export:", if (index_export_ok) "PASS" else "FAIL", "\n")
cat("Verification CSV export:", if (export_ok) "PASS" else "FAIL", "\n")
if (export_ok) cat("Saved:", output_path, "\n")
if (index_export_ok) cat("Saved:", index_path, "\n")
if (any(!phase8_verification$Passed)) {
  cat("\nFailed checks: inspect the diagnostics above and correct actual issues.\n")
  print(phase8_verification[!phase8_verification$Passed, ], row.names = FALSE)
}
cat("\nPHASE 8 AUTOMATED VERIFICATION:", if (phase8_pass) "PASS" else "FAIL", "\n")
cat("Manual review of screenshots, AI records and assignment requirements: REQUIRED\n")
cat("Phase 9 remains subject to explicit student approval.\n")
