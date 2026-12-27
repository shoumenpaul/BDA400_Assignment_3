# ==========================================================
# AI ASSISTANCE DECLARATION - DRAFT
# AI Tool: ChatGPT
# Purpose: Dataset design and R import guidance
# Prompts: Recorded in the AI interaction appendix
# Verification: Student execution and independent review
# Final declaration to be completed after verification
# ==========================================================

# Student: Shoumen Paul
# Course: BDA400 - Data Science Tools and Techniques
# Assignment 3 - Prompting R Functions with AI
# Phase 5 - Synthetic Dataset Preparation
# Data source: Synthetic educational data only

# Define the CSV file location
data_path <- file.path(
  "03_Data",
  "Synthetic_Water_Consumption.csv"
)

# Confirm that the file exists
stopifnot(file.exists(data_path))

# Import the CSV and recognize missing measurements
water_data <- read.csv(
  data_path,
  na.strings = c("", "NA"),
  stringsAsFactors = FALSE
)

# Display the first six observations
head(water_data)

# Inspect the data structure
str(water_data)

# Display the dataset dimensions
dim(water_data)

# Extract the numeric consumption vector
water_consumption <- water_data$Consumption_L

# Confirm the measurement field is numeric
is.numeric(water_consumption)

# Identify missing measurements
which(is.na(water_consumption))

# Inspect the complete dataset
View(water_data)

# ==========================================================
# INDEPENDENT BASE R STATISTICAL CROSS-CHECK
# ==========================================================

# Remove missing observations for statistical calculations
valid_consumption <- water_consumption[
  !is.na(water_consumption)
]

# Calculate the first quartile
r_q1 <- unname(
  quantile(valid_consumption, 0.25, type = 7)
)

# Calculate the third quartile
r_q3 <- unname(
  quantile(valid_consumption, 0.75, type = 7)
)

# Calculate the IQR using the built-in R function
r_iqr <- IQR(valid_consumption, type = 7)

# Specify the standard multiplier
r_multiplier <- 1.5

# Calculate independent statistical fences
r_lower <- r_q1 - r_multiplier * r_iqr
r_upper <- r_q3 + r_multiplier * r_iqr

# Display the independent results
r_summary <- data.frame(
  Measure = c(
    "Total Observations",
    "Valid Observations",
    "Missing Observations",
    "Minimum",
    "Maximum",
    "Mean",
    "Median",
    "Q1",
    "Q3",
    "IQR",
    "IQR Multiplier",
    "Lower Fence",
    "Upper Fence"
  ),
  Value = c(
    length(water_consumption),
    length(valid_consumption),
    sum(is.na(water_consumption)),
    min(valid_consumption),
    max(valid_consumption),
    mean(valid_consumption),
    median(valid_consumption),
    r_q1,
    r_q3,
    r_iqr,
    r_multiplier,
    r_lower,
    r_upper
  )
)

print(r_summary, row.names = FALSE)

# ==========================================================
# PHASE 5 - FINAL VERIFICATION
# ==========================================================

phase5_checks <- c(
  
  "Synthetic CSV exists" =
    file.exists(data_path),
  
  "Data preparation script exists" =
    file.exists("02_R_Scripts/03_Synthetic_Data.R"),
  
  "Dataset imported" =
    is.data.frame(water_data),
  
  "Expected row count" =
    nrow(water_data) == 30,
  
  "Expected column names" =
    identical(
      names(water_data),
      c(
        "Observation_ID",
        "Asset_ID",
        "Consumption_L",
        "Scenario"
      )
    ),
  
  "Unique observation IDs" =
    anyDuplicated(water_data$Observation_ID) == 0,
  
  "Unique asset IDs" =
    anyDuplicated(water_data$Asset_ID) == 0,
  
  "Numeric measurement field" =
    is.numeric(water_consumption),
  
  "Missing measurements present" =
    identical(
      which(is.na(water_consumption)),
      c(14L, 23L)
    ),
  
  "Valid measurements finite" =
    all(is.finite(valid_consumption)),
  
  "Quartiles in correct order" =
    r_q1 <= r_q3,
  
  "IQR calculation consistent" =
    isTRUE(all.equal(r_iqr, r_q3 - r_q1)),
  
  "Statistical fences in correct order" =
    r_lower <= r_q1 &&
    r_q3 <= r_upper
)

cat("\n===== PHASE 5 VERIFICATION =====\n\n")

print(
  data.frame(
    Requirement = names(phase5_checks),
    Status = ifelse(
      phase5_checks,
      "PASS",
      "FAIL"
    )
  ),
  row.names = FALSE
)

cat(
  "\nOverall R data preparation:",
  ifelse(all(phase5_checks), "PASS", "FAIL"),
  "\n"
)

cat(
  "Google Sheets comparison: REVIEW SEPARATELY\n"
)

cat(
  "Manual spot-check: REVIEW SEPARATELY\n"
)

cat(
  "Custom R function testing: PENDING PHASE 6\n"
)

cat("====================================\n")