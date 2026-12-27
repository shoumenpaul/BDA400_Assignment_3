# ============================================================
# CDI COLLEGE - Data Analytics with Capstone
# BDA400 - Data Science Tools and Techniques
# Assignment 3 - Prompting R Functions with AI
# Student: Shoumen Paul
# Project: Detecting Outliers in Infrastructure Asset
#          Measurements Using R and AI
# Script: 06_Phase7_Documentation_Verification.R
# Phase 7 - Results, reflection and documentation verification
#
# Rebuilt from the documented Phase 7 workflow after the
# original local script was accidentally overwritten.
# Run from the assignment project root:
# source("02_R_Scripts/06_Phase7_Documentation_Verification.R")
#
# Base R only. This script does not change any documentation
# or prior Phase 6 evidence. It writes only the Phase 7 CSV.
# Automated content checks are not a substitute for manual
# review of the documents, AI transcripts and screenshots.
# ============================================================

# 1. Project paths
if (!dir.exists("02_R_Scripts")) {
  stop("Open the BDA400_Assignment_3 project and run from its root. ",
       "Current directory: ", getwd(), call. = FALSE)
}

documentation_dir <- "06_Documentation"
verification_dir <- "04_Verification"
ai_dir <- file.path(documentation_dir, "AI_Interactions")

results_path <- file.path(documentation_dir, "Phase7_Results_Interpretation.md")
critical_path <- file.path(documentation_dir, "Phase7_Critical_Evaluation.md")
reflection_path <- file.path(documentation_dir, "Phase7_Student_Reflection.md")
declaration_path <- file.path(documentation_dir, "AI_Assistance_Declaration.md")
ai006_path <- file.path(ai_dir, "AI_006_Phase7_Results_and_Reflection.txt")

required_docs <- c(
  Results = results_path,
  Critical = critical_path,
  Reflection = reflection_path,
  Declaration = declaration_path,
  AI006 = ai006_path
)

# 2. File verification and safe text reading
check_regular_files <- function(paths) {
  info <- file.info(paths)
  exists <- file.exists(paths) & !is.na(info$isdir) & !info$isdir
  nonempty <- exists & !is.na(info$size) & info$size > 0
  data.frame(
    File = basename(paths),
    Exists = unname(exists),
    Size_Bytes = info$size,
    Status = ifelse(nonempty, "PASS", "FAIL"),
    stringsAsFactors = FALSE,
    row.names = NULL
  )
}

read_document <- function(path) {
  if (!file.exists(path) || isTRUE(file.info(path)$isdir)) {
    return(list(ok = FALSE, lines = character(), error = "File not found"))
  }
  tryCatch({
    # warn = FALSE avoids the harmless warning if the last line
    # of a text file has no terminating newline.
    x <- readLines(path, encoding = "UTF-8", warn = FALSE)
    if (length(x)) x[1L] <- sub("^\ufeff", "", x[1L])
    if (anyNA(x) || !all(validUTF8(x))) {
      return(list(ok = FALSE, lines = character(),
                  error = "Text is not valid UTF-8; resave the document as UTF-8"))
    }
    list(ok = TRUE, lines = x, error = "")
  }, error = function(e) {
    list(ok = FALSE, lines = character(), error = conditionMessage(e))
  })
}

doc_verification <- check_regular_files(required_docs)
documents <- lapply(required_docs, read_document)
readable <- vapply(documents, function(d) isTRUE(d$ok), logical(1))

cat("\n===== REQUIRED DOCUMENTATION FILES =====\n")
print(doc_verification, row.names = FALSE)
if (any(!readable)) {
  cat("\nUnreadable documents:\n")
  for (i in which(!readable)) {
    cat(basename(required_docs[i]), ":", documents[[i]]$error, "\n")
  }
}

# 3. Case-insensitive literal matching
#
# IMPORTANT: fixed = TRUE and ignore.case = TRUE used together
# caused the 28 repeated warnings in the original script.
# Normalize both term and text before literal matching instead.
has_term <- function(term, content) {
  if (!length(content) || is.na(term)) return(FALSE)
  any(grepl(tolower(term), tolower(content), fixed = TRUE), na.rm = TRUE)
}

has_any <- function(terms, content) {
  any(vapply(terms, has_term, logical(1), content = content))
}

# Check each required topic. Accept equivalent wording, not only
# one exact heading. Print missing topics so failures are actionable.
content_details <- data.frame(
  Document = character(), Topic = character(), Status = character(),
  stringsAsFactors = FALSE
)

check_topics <- function(key, groups) {
  doc <- documents[[key]]
  text <- paste(doc$lines, collapse = "\n")
  passed <- vapply(groups, function(terms) {
    isTRUE(doc$ok) && has_any(terms, text)
  }, logical(1))
  content_details <<- rbind(
    content_details,
    data.frame(
      Document = basename(required_docs[[key]]),
      Topic = names(groups),
      Status = ifelse(passed, "PASS", "FAIL"),
      stringsAsFactors = FALSE
    )
  )
  isTRUE(all(passed))
}

# 4. Results interpretation content
# These topical checks are reconstructed for the established
# 30-record synthetic dataset, with tolerance for display rounding.
results_content <- check_topics("Results", list(
  "Water consumption or infrastructure context" =
    c("water consumption", "water meter", "infrastructure"),
  "Interquartile range method" = c("IQR", "interquartile range"),
  "First quartile" = c("211.5", "211.50"),
  "Third quartile" = c("245.75"),
  "Interquartile range value" = c("34.25"),
  "Lower fence" = c("160.125", "160.13"),
  "Upper fence" = c("297.125", "297.13"),
  "Low outlier" = c("OBS019", "WM019", "15 L", "15 litres", "| 15 |"),
  "High outlier 950" = c("950"),
  "High outlier 1200" = c("1200", "1,200"),
  "Missing observations" = c("missing", "NA values"),
  "Retained observations" = c("retained", "cleaned", "normal observations"),
  "Statistical or operational interpretation" =
    c("interpretation", "investigat", "leakage", "meter malfunction", "unusual")
))

# 5. Critical evaluation content
critical_content <- check_topics("Critical", list(
  "Evaluation of AI or AI-generated code" =
    c("artificial intelligence", "ChatGPT", "AI-generated", "AI assistance", "AI"),
  "Strengths or benefits" =
    c("strength", "benefit", "advantage", "useful", "efficiency"),
  "Limitations or weaknesses" =
    c("limitation", "weakness", "risk", "drawback"),
  "Need for independent verification" =
    c("independent verification", "independent", "Google Sheets", "manual"),
  "Testing or validation" = c("testing", "test cases", "validation"),
  "Improvements or recommendations" =
    c("improve", "recommend", "future", "enhance")
))

# 6. Student reflection content
reflection_content <- check_topics("Reflection", list(
  "Learning or understanding" = c("learn", "understand", "knowledge", "experience"),
  "AI assistance or prompting" = c("ChatGPT", "prompt", "AI"),
  "Coding or practical work" = c("RStudio", "R function", "code", "script"),
  "Testing or verification" = c("test", "verif", "validat"),
  "Reflection on limitations or future work" =
    c("limitation", "challenge", "improve", "future", "next", "review")
))

# 7. AI assistance declaration content
declaration_content <- check_topics("Declaration", list(
  "AI assistance disclosed" = c("ChatGPT", "AI assistance", "artificial intelligence"),
  "Purpose or scope of AI use" =
    c("prompt", "code", "debug", "documentation", "testing"),
  "Human or student contribution" =
    c("human contribution", "student contribution", "student", "I reviewed", "I verified"),
  "Verification or responsibility" =
    c("verification", "verified", "responsibility", "review", "validation"),
  "Data or project context" =
    c("synthetic", "water consumption", "infrastructure", "assignment")
))

# 8. AI-006 interaction content
ai_record_content <- check_topics("AI006", list(
  "Interaction identifier" = c("AI-006", "AI_006"),
  "Phase 7 context" = c("Phase 7", "Results and Reflection", "Results Interpretation"),
  "Interaction date" = c("26/12/2026", "2026-12-26", "December 26, 2026", "26 Dec 2026"),
  "Interaction time" = c("10:55", "15:55"),
  "AI tool" = c("ChatGPT", "GPT"),
  "Prompt" = c("Exact Prompt", "Original Prompt", "APPROVED"),
  "Key AI response" = c("AI response", "Key response", "Response summary"),
  "Student evaluation or reflection" = c("student evaluation", "reflection", "evaluation"),
  "Human contribution" = c("human contribution", "student contribution", "student actions"),
  "Verification" = c("verification", "verified", "PASS")
))

cat("\n===== DOCUMENT CONTENT CHECKS =====\n")
print(content_details, row.names = FALSE)
content_failures <- content_details[content_details$Status == "FAIL", , drop = FALSE]
if (nrow(content_failures)) {
  cat("\nMissing required topics (review the corresponding document):\n")
  print(content_failures, row.names = FALSE)
}

# 9. Unresolved placeholder diagnostics
#
# Detect explicit unfilled template tokens rather than ordinary
# prose about placeholders or honest historical pending statuses.
# This does not automatically clear or edit any matching text.
#
# Example hits: [Insert actual prompt], [Model Version], [Date],
# [Your reflection], TODO: ..., TBD, <insert result>.
placeholder_patterns <- c(
  Bracketed_instruction =
    "\\[\\s*(insert|paste|enter|record|describe|summarize|summarise|confirm|replace|provide|add|write|complete|fill|actual|student to|your|to be|pending|not yet)\\b[^]]*\\]",
  Bracketed_field =
    "\\[\\s*(date|time|model( version)?|student name|name|prompt|response|actual result|result|evidence|reflection|verification status|filename|status|placeholder|tbd|todo|student|student evaluation|human contribution)\\s*\\]",
  Angle_instruction =
    "<\\s*(insert|paste|enter|replace|your|actual|tbd|todo)\\b[^>]*>",
  Curly_instruction =
    "\\{\\{?\\s*(insert|paste|enter|replace|your|actual|tbd|todo)\\b[^}]*\\}\\}?",
  Explicit_marker =
    "^\\s*(([-*]|[0-9]+[.)])\\s+)?(TODO|TBD|PLACEHOLDER)(\\s*[:=-].*|\\s*)$",
  Blank_field =
    "^\\s*(\\*\\*)?(Exact Prompt|Original Prompt|Original AI Response|Key Response|Student Evaluation|Human Contribution|Date|Time|Model Version|Verification Status)(\\*\\*)?\\s*:(\\*\\*)?\\s*(\\[\\s*\\]|_{3,}|\\.{3,}|TBD|TODO)\\s*$"
)

placeholder_details <- data.frame(
  File = character(), Line_Number = integer(),
  Pattern = character(), Content = character(),
  stringsAsFactors = FALSE
)

for (key in names(required_docs)) {
  doc <- documents[[key]]
  if (!isTRUE(doc$ok) || !length(doc$lines)) next
  for (rule in names(placeholder_patterns)) {
    # Regex matching: ignore.case is valid here because fixed
    # matching is NOT enabled. This preserves pattern semantics.
    hits <- grep(placeholder_patterns[[rule]], doc$lines,
                 ignore.case = TRUE, perl = TRUE)
    if (length(hits)) {
      placeholder_details <- rbind(
        placeholder_details,
        data.frame(
          File = basename(required_docs[[key]]),
          Line_Number = as.integer(hits),
          Pattern = rule,
          Content = trimws(doc$lines[hits]),
          stringsAsFactors = FALSE
        )
      )
    }
  }
}

if (nrow(placeholder_details)) {
  placeholder_details <- unique(placeholder_details)
  placeholder_details <- placeholder_details[
    order(placeholder_details$File, placeholder_details$Line_Number),
    , drop = FALSE
  ]
}
no_placeholders <- all(readable) && nrow(placeholder_details) == 0L

cat("\n===== UNRESOLVED PLACEHOLDER DIAGNOSTICS =====\n")
if (nrow(placeholder_details)) {
  print(placeholder_details, row.names = FALSE, right = FALSE)
  cat("\nReview the exact lines above. Replace genuinely unfinished fields\n")
  cat("with verified information. Do not invent missing metadata.\n")
} else if (!all(readable)) {
  cat("Cannot complete the placeholder check: documents are missing or unreadable.\n")
} else {
  cat("No specified unresolved placeholders detected.\n")
}
cat("Placeholder verification:", if (no_placeholders) "PASS" else "FAIL", "\n")

# 10. Supporting Phase 6 evidence
#
# Verify the six original CSV exports and final verification summary.
# Require expected row counts, PASS statuses where applicable, test
# IDs and detected outlier records; do not rerun or overwrite Phase 6.
phase6_files <- c(
  "Phase6_Combined_Test_Log.csv",
  "Phase6_Functional_Test_Log.csv",
  "Phase6_Argument_Validation_Log.csv",
  "Phase6_Version_Comparison.csv",
  "Phase6_Independent_Verification.csv",
  "Phase6_Detected_Outliers.csv",
  "Phase6_Final_Verification_Summary.csv"
)
phase6_rows <- c(30L, 14L, 16L, 6L, 7L, 3L, 16L)
phase6_paths <- file.path(verification_dir, phase6_files)

safe_csv <- function(path) {
  if (!file.exists(path)) return(NULL)
  tryCatch(
    read.csv(path, stringsAsFactors = FALSE,
             colClasses = "character", check.names = FALSE),
    error = function(e) {
      cat("Cannot read", basename(path), ":", conditionMessage(e), "\n")
      NULL
    }
  )
}

phase6_data <- lapply(phase6_paths, safe_csv)
phase6_actual_rows <- vapply(phase6_data, function(d) {
  if (is.null(d)) NA_integer_ else nrow(d)
}, integer(1))
phase6_pass <- vapply(seq_along(phase6_files), function(i) {
  d <- phase6_data[[i]]
  if (is.null(d) || nrow(d) != phase6_rows[i]) return(FALSE)
  if (i == 6L) {
    required <- c("Observation_ID", "Asset_ID", "Consumption_L")
    if (!all(required %in% names(d))) return(FALSE)
    expected_obs <- c("OBS019", "OBS027", "OBS030")
    if (anyDuplicated(d$Observation_ID) ||
        !setequal(d$Observation_ID, expected_obs)) return(FALSE)
    d <- d[match(expected_obs, d$Observation_ID), , drop = FALSE]
    consumption <- suppressWarnings(as.numeric(d$Consumption_L))
    return(identical(d$Asset_ID, c("WM019", "WM027", "WM030")) &&
             isTRUE(all.equal(consumption, c(15, 950, 1200))))
  }
  if (!"Status" %in% names(d) ||
      !isTRUE(all(trimws(d$Status) == "PASS"))) return(FALSE)
  if (i %in% 1:3) {
    if (!"Test_ID" %in% names(d) || anyDuplicated(d$Test_ID)) return(FALSE)
    expected <- switch(i,
      sprintf("TC%02d", 1:30),
      sprintf("TC%02d", 1:14),
      sprintf("TC%02d", 15:30)
    )
    return(setequal(d$Test_ID, expected))
  }
  TRUE
}, logical(1))

supporting_evidence <- data.frame(
  File = phase6_files,
  Expected_Rows = phase6_rows,
  Actual_Rows = phase6_actual_rows,
  Status = ifelse(phase6_pass, "PASS", "FAIL"),
  stringsAsFactors = FALSE
)
supporting_phase6_evidence <- isTRUE(all(phase6_pass))

cat("\n===== SUPPORTING PHASE 6 EVIDENCE =====\n")
print(supporting_evidence, row.names = FALSE)

# 11. Consolidate the original nine Phase 7 checks
verification_summary <- data.frame(
  Verification_Measure = c(
    "Required documentation files exist",
    "Required documentation files non-empty",
    "Results interpretation content",
    "Critical evaluation content",
    "Student reflection content",
    "AI assistance declaration content",
    "AI-006 interaction record content",
    "No specified unresolved placeholders",
    "Supporting Phase 6 evidence present"
  ),
  Passed = c(
    isTRUE(all(doc_verification$Exists)),
    isTRUE(all(doc_verification$Status == "PASS")) && all(readable),
    results_content,
    critical_content,
    reflection_content,
    declaration_content,
    ai_record_content,
    no_placeholders,
    supporting_phase6_evidence
  ),
  stringsAsFactors = FALSE
)
verification_summary$Passed[is.na(verification_summary$Passed)] <- FALSE
verification_summary$Status <- ifelse(
  verification_summary$Passed, "PASS", "FAIL"
)

# 12. Export Phase 7 verification summary (actual results)
# The filename matches the established Phase 7 workflow. A FAIL
# is intentionally kept in the CSV if a check fails.
export_path <- file.path(verification_dir, "Phase7_Documentation_Verification.csv")
csv_export_pass <- tryCatch({
  if (!dir.exists(verification_dir)) {
    dir.create(verification_dir, recursive = TRUE, showWarnings = FALSE)
  }
  write.csv(verification_summary, export_path, row.names = FALSE)
  reread <- read.csv(export_path, stringsAsFactors = FALSE)
  isTRUE(file.exists(export_path) &&
    nrow(reread) == 9L &&
    identical(names(reread), names(verification_summary)) &&
    identical(reread$Verification_Measure, verification_summary$Verification_Measure) &&
    identical(as.logical(reread$Passed), verification_summary$Passed) &&
    identical(reread$Status, verification_summary$Status))
}, error = function(e) {
  cat("CSV export error:", conditionMessage(e), "\n")
  FALSE
})

# 13. Display final verification results
phase7_final_pass <- isTRUE(all(verification_summary$Passed)) &&
  isTRUE(csv_export_pass)

cat("\n===== PHASE 7 VERIFICATION SUMMARY =====\n")
print(verification_summary[, c("Verification_Measure", "Status")],
      row.names = FALSE)

cat("\nTotal documentation checks:", nrow(verification_summary), "\n")
cat("Passed:", sum(verification_summary$Passed), "\n")
cat("Failed:", sum(!verification_summary$Passed), "\n")
cat("CSV export verification:", if (csv_export_pass) "PASS" else "FAIL", "\n")

if (!phase7_final_pass) {
  cat("\nReview the failed checks and diagnostics printed above.\n")
  cat("Do not replace actual FAIL values with PASS.\n")
}
cat("\nPHASE 7 AUTOMATED VERIFICATION:",
    if (phase7_final_pass) "PASS" else "FAIL", "\n")
cat("Manual documentation review: REQUIRED\n")
cat("Phase 8 remains subject to student approval.\n")
cat("\n===== END OF PHASE 7 VERIFICATION =====\n")
