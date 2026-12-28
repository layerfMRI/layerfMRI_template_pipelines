#!/bin/bash
# STEP 2: average the runs and remove the BOLD contamination from VASO (AFNI + LayNii)
#
# Input:  output/moco_{cbv,bold}_{1..6}.nii.gz
# Output: output/BOLD.nii.gz        BOLD, run average, 400 volumes, TR 1.844 s
#         output/VASO.nii.gz        BOLD-corrected VASO, same timing
#         output/structure.nii.gz   mean VASO: T1-weighted, no distortion mismatch;
#                                   the anatomical reference for drawing ROIs
#
# Background on the correction: https://layerfmri.com/baddi/

cd "$(dirname "$0")/.."

# All runs have the same task timing, so they can be averaged.
3dMean -overwrite -prefix output/mean_cbv.nii.gz  output/moco_cbv_?.nii.gz
3dMean -overwrite -prefix output/mean_bold.nii.gz output/moco_bold_?.nii.gz

# Nulled and not-nulled images are acquired one after the other (1.844 s apart).
# The correction divides them, so they must refer to the same time points:
# (a) interpolate both to twice the sampling rate
3dUpsample -overwrite -datum short -n 2 -prefix output/Nulled.nii.gz -input output/mean_cbv.nii.gz
3dUpsample -overwrite -datum short -n 2 -prefix output/tmp.nii.gz    -input output/mean_bold.nii.gz
# (b) BOLD comes second in each pair: delay it by one (upsampled) volume
3dTcat -overwrite -prefix output/BOLD.nii.gz output/tmp.nii.gz'[0]' output/tmp.nii.gz'[0..398]'
rm output/tmp.nii.gz

# the TR in the Siemens 3D-EPI header is the TR of one excitation: set the volume TR
3drefit -TR 1.844 output/Nulled.nii.gz
3drefit -TR 1.844 output/BOLD.nii.gz

# BOLD correction: VASO = Nulled / BOLD
LN_BOCO -Nulled output/Nulled.nii.gz -BOLD output/BOLD.nii.gz -output output/VASO.nii.gz
mv output/VASO_VASO_LN.nii.gz output/VASO.nii.gz   # LN_BOCO adds a suffix to the name
3drefit -TR 1.844 output/VASO.nii.gz

3dTstat -overwrite -mean -prefix output/structure.nii.gz output/VASO.nii.gz'[1..$]'

# quality maps: mean, tSNR, skew, kurtosis, autocorrelation, ...
LN_SKEW -input output/BOLD.nii.gz
LN_SKEW -input output/VASO.nii.gz
