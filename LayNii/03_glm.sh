#!/bin/bash
# STEP 3: activation maps (AFNI)
#
# Input:  output/{BOLD,VASO}.nii.gz
# Output: output/{BOLD,VASO}_tstat.nii.gz   t-values
#         output/{BOLD,VASO}_psc.nii.gz     percent signal change
#
# VASO signal goes DOWN with activation. The VASO maps are multiplied by -1,
# so that activation is positive in all output maps.

cd "$(dirname "$0")/.."

# Task: 8 volume pairs rest, then 12 x (8 pairs checkerboard, 8 pairs rest).
# Onsets in seconds: 3.688 x (8 + 16 x N), N = 0..11
onsets="1D: 29.50 88.51 147.52 206.53 265.54 324.54 383.55 442.56 501.57 560.58 619.58 678.59"

for contrast in BOLD VASO; do
  if [ $contrast = VASO ]; then sign=-1; else sign=1; fi

  3dDeconvolve -overwrite -jobs 8                   \
      -input       output/$contrast.nii.gz          \
      -polort      a                                \
      -num_stimts  1                                \
      -stim_times  1 "$onsets" 'UBLOCK(29.5,1)'     \
      -stim_label  1 Task                           \
      -tout                                         \
      -x1D         output/${contrast}_design        \
      -bucket      output/${contrast}_stats.nii.gz

  # sub-brick 1 = beta, sub-brick 2 = t-value
  3dcalc -overwrite -a output/${contrast}_stats.nii.gz'[2]' -expr "$sign*a" \
         -prefix output/${contrast}_tstat.nii.gz

  3dTstat -overwrite -mean -prefix output/${contrast}_mean.nii.gz output/$contrast.nii.gz
  3dcalc -overwrite -a output/${contrast}_stats.nii.gz'[1]' -b output/${contrast}_mean.nii.gz \
         -expr "$sign*100*a/b" -prefix output/${contrast}_psc.nii.gz
done
