# Detecting Outliers in Infrastructure Asset Measurements Using R and AI

**Student:** Shoumen Paul  
**Institution:** CDI College  
**Program:** Data Analytics with Capstone  
**Course:** BDA400 — Data Science Tools and Techniques  
**Assignment:** Assignment 3 — Prompting R Functions with AI  
**Revision:** December 26, 2026

## AI assistance declaration — review before submission

ChatGPT assisted with drafting and refining the R function, explanation, test design, debugging guidance and documentation. The student confirmed completion and personal verification of Phases 1–7. The Phase 8 integration materials are AI-assisted drafts; the student must run and review the new checks. See [AI_Assistance_Declaration.md](06_Documentation/AI_Assistance_Declaration.md) and the exact prompts and key responses in [AI_Interactions](06_Documentation/AI_Interactions/). Before submission, the student must reconcile the declaration with all AI use, including Phase 8, and use the assignment's required declaration at the top of every submitted file.

## Project overview and objectives

This project demonstrates how iterative AI prompts can support development, refinement, explanation and independent testing of an R function for detecting and removing statistical outliers from a numeric vector. The application is a synthetic municipal water-meter quality-control scenario, based on infrastructure asset data management. Preserve the original observations and use statistical flags for investigation rather than automatically deleting real records.

Original task description: remove statistical outliers from a numeric vector of infrastructure asset measurements using the interquartile range (IQR) method. Retain the exact original task wording in the original AI interaction record.

Objectives:

- Preserve the initial AI-generated Version 1.0 and its prompt.
- Refine Version 2.0 for readability, argument validation and missing-value handling.
- Explain the code and compare the two implementations.
- Validate results in Google Sheets, independent base R, and a manual self spot-check.
- Document test cases, debugging, results, limitations and human contributions.

## Dataset

[03_Data/Synthetic_Water_Consumption.csv](03_Data/Synthetic_Water_Consumption.csv) contains 30 synthetic water consumption records. No real municipal, customer or personal data are used.

| Field | Meaning |
|---|---|
| Observation_ID | Unique synthetic observation identifier |
| Asset_ID | Synthetic water meter identifier |
| Consumption_L | Water consumption in litres; may be missing |
| Scenario | Synthetic scenario label |

## Methodology: interquartile range (IQR)

Calculate Q1 and Q3 on non-missing measurements using the inclusive quartile convention (R quantile type 7; Google Sheets QUARTILE.INC). IQR = Q3 − Q1. The lower fence is Q1 − 1.5 × IQR; the upper fence is Q3 + 1.5 × IQR. Values strictly outside the fences are flagged. Values exactly equal to a fence are retained. Missing values are excluded from the default analysis and are not classified as outliers.

## Previously verified results

The values below are reproduced from the approved Phase 7 results interpretation and Phase 6 verification records, not newly calculated by AI.

| Measure | Verified result |
|---|---:|
| Original records | 30 |
| Valid measurements | 28 |
| Missing measurements | 2 |
| Q1 | 211.50 L |
| Median | 229.00 L |
| Q3 | 245.75 L |
| IQR | 34.25 L |
| Lower fence | 160.125 L |
| Upper fence | 297.125 L |
| Outliers | 3 |
| Retained readings | 25 |

| Observation_ID | Asset_ID | Consumption_L | Classification |
|---|---|---:|---|
| OBS019 | WM019 | 15 | Lower outlier |
| OBS027 | WM027 | 950 | Upper outlier |
| OBS030 | WM030 | 1200 | Upper outlier |

Missing observations: OBS014 and OBS023. Record reconciliation: 30 = 25 retained + 3 outliers + 2 missing. Previously reported outlier proportion: 10.71% of valid measurements.

## Requirements and function usage

Use RStudio Desktop with base R, the local project files, and the existing Google Sheets workbook. Open the RStudio project at its root. No new external dataset or R package is required for the Phase 8 check.

```r
water_data <- read.csv("03_Data/Synthetic_Water_Consumption.csv",
                       stringsAsFactors = FALSE)
v1_env <- new.env()
v2_env <- new.env()
source("02_R_Scripts/01_Original_Function.R", local = v1_env)
source("02_R_Scripts/02_Refined_Function.R", local = v2_env)
x <- water_data$Consumption_L
v1 <- v1_env$remove_outliers_iqr(x)
v2 <- v2_env$remove_outliers_iqr(x, multiplier = 1.5, na.rm = TRUE)
print(v2)
names(v2)
```

The two environments preserve both implementations under their shared function name. Version 1.0 takes only x; Version 2.0 additionally accepts multiplier and na.rm. The Phase 6 testing script verifies the implemented cleaned_data and outliers fields. Consult the actual R scripts and the code explanation for their complete return contracts; the historical AI draft is not necessarily identical to the saved implementation.

## Testing and verification

| Previously approved check | Result |
|---|---:|
| Functional cases TC01–TC14 | 14/14 PASS |
| Argument validation TC15–TC30 | 16/16 PASS |
| Combined automated tests | 30/30 PASS |
| Version comparison | 6/6 PASS |
| Independent statistical checks | 7/7 PASS |
| Phase 6 final automated verification | 16/16 PASS |
| Phase 7 documentation verification | 9/9 PASS |

The primary calculation was performed in Google Sheets, followed by independent base R calculations and manual spot-checking. Prior results should be preserved. The new project-integration script does not source or overwrite earlier work. It generates an index of actual local screenshot files and verifies the saved project evidence.

```r
source("02_R_Scripts/07_Phase8_Project_Verification.R")
```

The script produces 12 integration check rows in [Phase8_Project_Verification.csv](04_Verification/Phase8_Project_Verification.csv) and the [Project_Evidence_Index.csv](06_Documentation/Project_Evidence_Index.csv). A successfully written CSV may contain FAIL rows; CSV integrity and overall verification are assessed separately. Phase 8 is pending execution and manual review.

## Project folder structure

```text
BDA400_Assignment_3/
  README.md
  01_Instructions/
  02_R_Scripts/
    01_Original_Function.R
    02_Refined_Function.R
    03_Synthetic_Data.R
    04_Function_Testing.R
    05_Phase6_Final_Verification.R
    06_Phase7_Documentation_Verification.R
    07_Phase8_Project_Verification.R
  03_Data/
    Synthetic_Water_Consumption.csv
  04_Verification/
    Phase6_Combined_Test_Log.csv
    Phase6_Functional_Test_Log.csv
    Phase6_Argument_Validation_Log.csv
    Phase6_Version_Comparison.csv
    Phase6_Independent_Verification.csv
    Phase6_Detected_Outliers.csv
    Phase6_Final_Verification_Summary.csv
    Phase7_Documentation_Verification.csv
    Phase8_Project_Verification.csv   (generated)
  05_Evidence/
    RStudio_Screenshots/
    Google_Sheets_Screenshots/
  06_Documentation/
    Version_2.0_Code_Explanation.md
    Phase6_Debugging_and_Limitations.md
    Phase7_Results_Interpretation.md
    Phase7_Critical_Evaluation.md
    Phase7_Student_Reflection.md
    AI_Assistance_Declaration.md
    Project_Reproduction_Guide.md
    Project_Evidence_Index.csv       (generated)
    AI_Interactions/
  07_Final_Submission/
```

This is a key-file inventory, not an exhaustive list. Do not delete other previously approved files.

## Limitations

- Synthetic measurements do not validate performance on real municipal water records.
- IQR outliers may be legitimate unusual consumption, a leak indicator, a meter issue, or a data entry error; investigate before altering source data.
- Sample size, skewness, seasonality, zero IQR and the chosen multiplier influence flagging.
- Missing-value exclusion is not a remedy for missing-data bias.
- Passing tests checks the defined cases, not every possible input. Automated documentation checks cannot establish student authorship or screenshot accuracy.

## Supporting documentation

- [Project_Reproduction_Guide.md](06_Documentation/Project_Reproduction_Guide.md)
- [Version_2.0_Code_Explanation.md](06_Documentation/Version_2.0_Code_Explanation.md)
- [Phase6_Debugging_and_Limitations.md](06_Documentation/Phase6_Debugging_and_Limitations.md)
- [Phase7_Results_Interpretation.md](06_Documentation/Phase7_Results_Interpretation.md)
- [Phase7_Critical_Evaluation.md](06_Documentation/Phase7_Critical_Evaluation.md)
- [Phase7_Student_Reflection.md](06_Documentation/Phase7_Student_Reflection.md)

## Status and submission requirements

Phases 1–7: student approved. Phase 8: documentation, integration checks and actual screenshot review pending. Phase 9: wait for student approval.

The assignment requires the original task description, clearly commented original and refined functions, prompts and key responses in an appendix, actual output evidence, a 4–5 sentence debugging reflection, a 150–200 word final reflection, and a declaration at the top of each submitted file. The required naming conventions for the final deliverables are Paul_AI_RFunction_Assignment.R and Paul_Reflection.docx. This README and the integration materials support preparation; they are not replacements for the required final files. GitHub publication is not required by the instruction PDF.
