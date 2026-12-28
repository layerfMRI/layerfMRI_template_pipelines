# Known issues in the 2025 scripts and the shared data

This list describes the scripts used in the October 2025 course. They are in `archive/scripts_2025/` and in the Dataverse release. The revised pipelines in `LayNii/` and `Freesurfer/` (December 2026) fix items 1 to 9, 11 and 13. Items 10, 12 and 14 to 16 are open.

## Found during the revision (December 2026)

### A. One of the 12 shared runs is NORDIC-denoised
`VASOplus_BOLD_across_runs/S07_VASO_fMRI_AP_run1_cbv_magnitude1.nii.gz` was overwritten by the output of `00_NORDIC.sh`. The other 11 runs are not denoised. The original is `data_from_scanner/nii/S7_VASO_fMRI_AP_run1_cbv_magnitude1.nii.gz`. The revised `nordic.sh` writes to a new folder and never changes the input.

### B. Size of the onset error (item 1)
With the same data and only the 10th onset corrected, the median response in active voxels increases by about 20 % (BOLD and VASO), the BOLD t-values by 40 % and the VASO t-values by 25 %. All shared `beta_*`, `tstat_*`, `cond_1a` and `cond_2a` files, and the profiles made from them, are affected.

### C. The ROI files have different header origins
`rim.nii.gz`, `rim_slice_wise.nii.gz` and `rim_sulcus.nii.gz` have the same voxel grid (900 x 892 x 96), but three different origins in the header. They fit the data voxel by voxel, not by header coordinates. LayNii uses the voxel grid and is not affected. The revised pipelines use only `rim_sulcus`. Each pipeline has a copy that fits its own data.

### D. Steps that were missing between the scripts
- Copying `cond_*` and `structure.nii.gz` from the GLM folder to the layering folder.
- Creating the statistics table from the layer profiles (now `07_profiles_per_run.sh`).
- Creating `EPI_AP` and `EPI_PA` for the distortion correction. `EPI_AP` is the mean VASO image. How the shared `EPI_PA` was made is not documented. The revised script aligns the PA scan (S19/S20) to the AP image, which gives a similar image (r = 0.84).

### E. Head motion mistaken for distortion
The PA scan was acquired after run 3. The AP image of the optional LayNii distortion correction is aligned to run 1, about 5 mm away. Without aligning the two first, this motion appears as a distortion of about 4 mm in V1. Measured correctly, the distortion in V1 varies by about 0.5 mm. The revised scripts account for the motion.

### F. Automatic registration of the slab to the T1 (LayNii, optional)
The `antsRegistration` command in `Alignment/08_regiser_with_anat.sh` makes the alignment worse than its starting point, the manual matrix from ITK-SNAP. The revised script uses the manual matrix only.

### G. `-iresp` in the GLM
The `HRF_*` files show the assumed block model scaled by the effect size, not a measured time course. They were removed from the revised GLM. Use `optional/early_late_response.sh` for a model-free time course.

## High impact: affects results

### 1. Wrong block onset in the AFNI GLM
**Files:** `VASOplus_BOLD_across_runs/03_activation_GLM.sh` (also `03afni_GLM.sh` in the local `VASOplus_BOLD/`, `BOLD_only/` and `BOLD_only_across_runs/` folders)

The 10th onset is `650.58`; it should be `560.58`, because 3.688 × (8 + 9·16) = 560.6. `Freesurfer/other/design.txt` and the BrainVoyager `.prt` files have the correct value. With the typo, the GLM models a stimulus block during a rest period (649–679 s) and misses block 10.

```
stim_times="1D: 29.5 88.51 147.52 206.53 265.54 324.54 383.55 442.56 501.57 560.58 619.59 678.59"
```

The `tstat_*`, `beta_*`, `cond_1a` and `cond_2a` outputs in this folder were computed with the typo.

### 2. Early/late response script
**File:** `VASOplus_BOLD_across_runs/03_activation_TimeEarlyLate.sh`

- `3dMean` and `3dCalc` should be `3dmean` and `3dcalc`. The capitalised names only work on case-insensitive file systems (macOS default), not on Linux.
- The trial average is written to `trial_averages.nii.gz`, but the % signal change is then computed from `BOLD.nii.gz`, which is only the first trial. The two `3dcalc` calls should probably read `trial_averages.nii.gz`.
- The undershoot expression `((a+b)/-(d+e)/2)/((d+e)/2)*100` is malformed. It should be `((a+b)/2-(d+e)/2)/((d+e)/2)*100`.
- `cond_1b.nii.gz` is first copied from `beta_percent_beta_VASO.nii.gz` and then overwritten. Remove the first `cp`.
- `beta_percent_beta_VASO.nii.gz` is created by `03_activation_GLM.sh`, so this script only works after that one.

### 3. Condition labels disagree between scripts
`03_activation_GLM.sh` writes VASO to `cond_1a` and BOLD to `cond_2a`. `Layerification/06_extracting_profiles.sh` says `cond_1a` is BOLD and `cond_2a` is VASO, and describes `1b`/`2b` as "early"/"late" BOLD. They are actually the main response and the post-stimulus undershoot. The `1dplot` y-axis says "percent", but `cond_1a`/`cond_2a` are t-statistics. Suggest making the comments match the GLM script (see the table in README §5.2).

### 4. Run label typo in the statistics table
**File:** `Layer_statistics/d1.tbl`

Row 21 (`S1 1 7.14999 -1`) should be labelled `S2`: S1 has 21 rows and S2 has 19. The value for `S2` layer 10, condition 1 (44.8) is far above layer 9 (24.6) and should be checked. `d1-stat.txt` and `d1-prediction.txt` were computed from this table.

### 5. FreeSurfer across-run averaging does not run as called
**Files:** `FreeSurfer/avg_zstat.sh`, `FreeSurfer/PIPELINE.sh`

- `cd $$1` should be `cd $1` (`$$` is the process ID).
- `avg_zstat.sh` expects 4 arguments (path, stem, run IDs, output dir), but `PIPELINE.sh` passes 3, so the run list becomes the stem and the output directory is empty. Because the run IDs already contain the full file stem, call it as:
  ```
  $SCRIPT_PATH/avg_zstat.sh $SUBJECTS_DIR/$SUBJECT/$FUNC "" "$RUNS" $ZDIR
  ```
  Note that `stem=$1/$2` then gives `path/`, followed by the run ID.

## Medium impact: fails or needs manual work

### 6. `seq` formatting on macOS (FreeSurfer)
`PIPELINE.sh` builds surface names with `lab=0${i/./}` from `seq 0 0.1 1`. GNU `seq` prints `0.0 … 1.0` (→ `000 … 010`), but macOS `seq` prints `0 … 1` (→ `00 … 01`), so the first and last surfaces are not found. Use `seq -f "%.1f" 0 0.1 1`. Also, `sed -i '…'` needs `sed -i '' '…'` on macOS.

### 7. Hard-coded paths (FreeSurfer)
`PIPELINE.sh` sets `SUBJECTS_DIR=/data`, `SUBJECT=user14`, `SCRIPT_PATH=/home/user14@cmrr.umn.edu/scripts` (workshop server) and leaves `FUNC=` empty. Run names (`S27_…run4…`) are hard-coded. Users must edit these.

### 8. Missing inputs in the BOLD-correction script
**File:** `VASOplus_BOLD_across_runs/02_BOCO_cbvbold_across_runs.sh`

`LN_MP2RAGE_DNOISE` reads `mean_nulled.nii.gz` and `mean_notnulled.nii.gz`, which no script creates. Add, for example:
```
3dTstat -overwrite -mean -prefix mean_nulled.nii.gz    Nulled_intemp.nii.gz
3dTstat -overwrite -mean -prefix mean_notnulled.nii.gz BOLD_intemp.nii.gz
```

### 9. Wrong file name in the ANTs registration
**File:** `Alignment/08_regiser_with_anat.sh`

The SyN stage uses `MI[T1.nii,EPI.nii.gz,…]`, but the file is `EPI.nii`. (The script name also has a typo: "regiser".)

### 10. T1234 preparation
**Files:** `T1234/01_MOCO_T1234_SPACE.sh`, `T1234/02_T1_prep_SPACE.sh`

- The comment in `01_` says index 100 is PA and 101 is AP ("probably"). Files are globbed alphabetically (`S21_…AP` before `S29_…PA`), so 100 = AP and 101 = PA. `02_` uses the correct mapping.
- `3dcalc` writes `UNI_AP.nii`, but `LN_MP2RAGE_DNOISE` reads `UNI_AP.nii.gz` (same for PA).
- The SPM batch `Bias_field_script_job.m` that creates the `m*` bias-corrected files is not included. The MATLAB path is hard-coded for macOS.

### 11. NORDIC download links missing
**File:** `VASOplus_BOLD_across_runs/00_NORDIC.sh`

The "available here:" lines are empty. `NIFTI_NORDIC.m` is at https://github.com/SteenMoeller/NORDIC_Raw. Add the source for `NORDIC_wrapper_noise.m` (Lasse Knudsen).

## Low impact: documentation and packaging

12. `as_shared/Freesurfer/` contains no scripts. They are in the separate `FreeSurfer/` folder and should be added to the next Dataverse version.
13. `FreeSurfer/surfSM_demo.sh`: `--tan-weights dstance` should be `distance`; surface naming (`midgray_` vs `midgray.`) is inconsistent within the demo.
14. `prep_on_server.sh` contains workshop-server paths and Dropbox links. Consider removing it from the public release or marking it clearly as workshop-only.
15. The Dataverse record has a one-line description, no keywords, a single author, and the affiliation "NIH". A fuller description is drafted in `DATAVERSE_DESCRIPTION.md`.
16. The October 2025 course was the third layer-fMRI hands-on course in this format, but the YouTube video descriptions call it the "4th layer-fMRI educational workshop". Correct the YouTube descriptions.
