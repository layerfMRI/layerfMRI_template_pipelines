#!/bin/bash
# OPTIONAL: NORDIC denoising, before step 1 (MATLAB)
#
# Input:  data/S*_AP_run*_magnitude1.nii.gz      (the 2 last volumes are noise scans)
# Output: data_nordic/  the same file names, denoised. data/ is not changed.
#         To use it: replace data/ by data_nordic/ in 01_moco.sh.
#
# NIFTI_NORDIC.m:        https://github.com/SteenMoeller/NORDIC_Raw
# NORDIC_wrapper_noise.m: Lasse Knudsen, settings for VASO, https://doi.org/10.3389/fnins.2024.1499762

SCRIPTS=$(cd "$(dirname "$0")" && pwd)
MATLAB=/Applications/MATLAB_R2025a.app/bin/matlab
cd "$(dirname "$0")/../.."
mkdir -p data_nordic

for input in data/S*_AP_run*_magnitude1.nii.gz; do
  name=$(basename $input)
  cp $input data_nordic/$name
  (cd data_nordic && $MATLAB -batch "addpath('$SCRIPTS'); NORDIC_wrapper_noise('$name')")
  mv data_nordic/NORDIC_$name.nii.gz data_nordic/$name
done
