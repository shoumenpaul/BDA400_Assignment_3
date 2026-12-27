# Project Reproduction Guide

**Student:** Shoumen Paul  
**Institution:** CDI College  
**Course:** BDA400 — Data Science Tools and Techniques  
**Assignment:** Assignment 3 — Prompting R Functions with AI  
**Project:** Detecting Outliers in Infrastructure Asset Measurements Using R and AI  
**Revision:** December 26, 2026

## AI assistance declaration — review before submission

ChatGPT assisted with drafting these reproduction instructions. The student must perform the steps, check and document actual results, and confirm the AI assistance record. Refer to AI_Assistance_Declaration.md and AI_Interactions/ for the full declaration and prompts. The final submitted files must contain the assignment's required declaration at the top.

## 1. Purpose and software requirements

This guide describes how to reproduce the analysis and verify project integration without unnecessarily repeating approved work. Use RStudio Desktop, base R, the project data and logs, and the existing Google Sheets workbook. No external dataset is needed.

## 2. Open the project and confirm the working directory

In RStudio, select **File > Open Project** and open the existing .Rproj file for BDA400_Assignment_3. Run in the Console:

```r
getwd()
list.files()
stopifnot(dir.exists("02_R_Scripts"),
          dir.exists("03_Data"),
          dir.exists("04_Verification"),
          dir.exists("06_Documentation"))
```

Use project-relative paths. Do not run scripts from the scripts subfolder or replace the project path with a personal absolute Windows path.

## 3. Inspect the original synthetic dataset

```r
water_data <- read.csv("03_Data/Synthetic_Water_Consumption.csv",
                       stringsAsFactors = FALSE)
str(water_data)
head(water_data)
stopifnot(nrow(water_data) == 30L,
          all(c("Observation_ID", "Asset_ID", "Consumption_L", "Scenario") %in%
              names(water_data)),
          is.numeric(water_data$Consumption_L))
```

The verified file contains 30 records and two missing measurements. The existing 03_Synthetic_Data.R implements dataset preparation; inspect it before rerunning because it may regenerate or overwrite the existing CSV.

## 4. Reproduce the function comparison (optional review)

The original and refined functions use the same implemented name. Load them separately and use their correct signatures:

```r
v1_env <- new.env()
v2_env <- new.env()
source("02_R_Scripts/01_Original_Function.R", local = v1_env)
source("02_R_Scripts/02_Refined_Function.R", local = v2_env)
x <- water_data$Consumption_L
args(v1_env$remove_outliers_iqr)
args(v2_env$remove_outliers_iqr)
v1 <- v1_env$remove_outliers_iqr(x)
v2 <- v2_env$remove_outliers_iqr(x, multiplier = 1.5, na.rm = TRUE)
print(v1)
print(v2)
all.equal(v1$cleaned_data, v2$cleaned_data)
all.equal(v1$outliers, v2$outliers)
```

Do not pass multiplier or na.rm to Version 1.0. The six prior comparison checks were approved in Phase 6. This example is for independent reproduction; routine Phase 8 checks reuse the approved logs.

## 5. Independent statistical verification (optional reproduction)

Use Google Sheets as the primary calculation. The following independent base R code reproduces the statistical calculation when run by the student.

```r
x <- water_data$Consumption_L
valid <- !is.na(x)
q <- quantile(x[valid], c(0.25, 0.75), type = 7, names = FALSE)
iqr <- q[2] - q[1]
lower <- q[1] - 1.5 * iqr
upper <- q[2] + 1.5 * iqr
flag <- rep(FALSE, length(x))
flag[valid] <- x[valid] < lower | x[valid] > upper
print(c(Q1 = q[1], Q3 = q[2], IQR = iqr,
        Lower = lower, Upper = upper))
print(water_data[flag, ])
print(c(Original = length(x), Missing = sum(!valid),
        Outliers = sum(flag), Retained = sum(valid & !flag)))
```

Previously verified targets: Q1 211.5 L, Q3 245.75 L, IQR 34.25 L, lower fence 160.125 L, upper fence 297.125 L; 30 original, 2 missing, 28 valid, 3 outliers and 25 retained. The observed outlier records were OBS019/WM019/15 L, OBS027/WM027/950 L and OBS030/WM030/1200 L. Compare actual results and do not overwrite evidence merely to obtain a PASS.

In Google Sheets, review the existing QUARTILE.INC formulas, the same 1.5 multiplier, missing-value treatment and classifications. Revisit the manual self spot-check if any discrepancy appears.

## 6. Preserve Phase 6 and 7 verification

Existing verified scripts:

- 02_R_Scripts/04_Function_Testing.R — 30 approved automated cases, six version comparisons and independent verification.
- 02_R_Scripts/05_Phase6_Final_Verification.R — 16 approved final checks.
- 02_R_Scripts/06_Phase7_Documentation_Verification.R — nine approved documentation checks.

Routine Phase 8 does not require re-executing them. If a discrepancy requires re-execution, back up the existing CSV exports first and assess the affected evidence. Review the script before sourcing it.

## 7. Run the Phase 8 integration check

Save the new files in the locations below, retaining their exact names:

| File | Folder relative to project root |
|---|---|
| README.md | Project root |
| Project_Reproduction_Guide.md | 06_Documentation/ |
| AI_007_Phase8_Project_Integration.txt | 06_Documentation/AI_Interactions/ |
| 07_Phase8_Project_Verification.R | 02_R_Scripts/ |

Ensure the prior screenshots are in 05_Evidence/ and its subfolders. Complete the actual model/timestamp and student review fields in AI-007. Run only:

```r
source("02_R_Scripts/07_Phase8_Project_Verification.R")
```

This will index image files in 05_Evidence/ and check the local files, syntax of the seven scripts, dataset structure, existing test logs, previous verification summaries, documentation, evidence paths and dataset reconciliation. It exports actual results only. It never runs earlier scripts.

Generated outputs:

- 06_Documentation/Project_Evidence_Index.csv
- 04_Verification/Phase8_Project_Verification.csv

Inspect both files in RStudio:

```r
View(read.csv("06_Documentation/Project_Evidence_Index.csv"))
p8 <- read.csv("04_Verification/Phase8_Project_Verification.csv")
View(p8)
table(p8$Status, useNA = "ifany")
```

The target is 12/12 PASS, 0 FAIL and successful read-back of both generated CSVs. A valid exported FAIL is still a failed check. Correct the reported issue, not the status value.

## 8. Update Google Sheets and screenshot evidence

Add the actual AI-007 details to the existing AI Interaction Log (keep its existing headers). Add or import the actual Phase8_Project_Verification.csv in a new tab named Phase8_Project_Verification. Confirm there are 12 check rows, and use COUNTIF on the actual Status column to count PASS and FAIL.

Use the Windows Snipping Tool (Win + Shift + S) to capture genuine screenshots. Save evidence under 05_Evidence/RStudio_Screenshots or 05_Evidence/Google_Sheets_Screenshots, as appropriate. Preserve all earlier evidence.

| Evidence filename | Content |
|---|---|
| P08_S01_Project_Inventory.png | RStudio project folders or recursive file listing |
| P08_S02_Project_README.png | README open, showing overview and verified results |
| P08_S03_Project_Reproduction_Guide.png | Guide open, showing reproduction commands |
| P08_S04_Project_Evidence_Index.png | Local generated evidence index opened |
| P08_S05_Sheets_AI_Interaction_Log.png | AI-007 row in existing log |
| P08_S06_R_Project_Verification_PASS.png | Actual 12/12 PASS, zero failed and CSV export status, if achieved |
| P08_S07_Sheets_Project_Verification_PASS.png | Actual imported verification table and counts, if achieved |

If a check fails, preserve the actual failure until corrected. Do not name failure evidence PASS. After capturing all Phase 8 evidence, rerun the integration script once to refresh the evidence index; Phase 8 screenshot coverage itself is a manual review to avoid requiring a screenshot of a check before the check runs.

## 9. Troubleshooting

- Wrong path: use getwd() and list.files(); check the exact local filenames and extensions (including hidden Windows extensions).
- Missing prior log: restore the previously verified original file. Do not regenerate every earlier phase by default.
- Missing screenshot: check the image and filename in 05_Evidence. The script checks key Phase 2–7 IDs; review the complete index manually.
- Unreadable CSV: close Excel, correct the format, and verify the headers match the existing export.
- Document topic failure: review the diagnostic and the actual content; do not add misleading text solely to satisfy a check.
- Dataset mismatch: verify the input against Google Sheets and prior records. Keep the original CSV unchanged while investigating.
- Failed file export: check directory permissions and whether a file is open in another program.

## 10. Final manual review and approval

Review the README, guide, code, evidence index, AI records, actual test outputs, original data, and screenshots. Automated PASS confirms only the listed checks. It does not replace human verification, transcript accuracy, or compliance with the instructor's requirements.

Phase 8 remains pending until the student reviews the actual results. Stop and obtain explicit student approval before starting Phase 9.
