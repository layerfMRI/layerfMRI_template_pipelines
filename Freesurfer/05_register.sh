#!/bin/bash
# STEP 5: registration of the fMRI data to the anatomy (FreeSurfer)
#
# Input:  output/moco_bold_{1..6}.nii.gz
#         data/S09_VASO_fMRI_AP_run1_bold_magnitude1.nii.gz
#         other/reg_init.lta   approximate alignment. The anatomy is from another
#                              session, so the headers alone are not a good start.
# Output: output/run{1..6}.lta   each run -> anatomy (6 parameters), used for BOLD and VASO
#         output/roi.lta         the space in which the LayNii ROIs were drawn -> anatomy
#
# The fMRI data are not resampled. The registrations are applied in steps 6 and 7.

source "$(dirname "$0")/setup.sh"
cd $SUBJECTS_DIR

# the volume each run was aligned to in step 3
for run in 1 2 3 4 5 6; do
  fslroi output/moco_bold_$run output/run$run 100 1
done
# the LayNii pipeline, and therefore the ROIs, are aligned to the beginning of run 1
fslroi data/S09_VASO_fMRI_AP_run1_bold_magnitude1 output/roi 4 1

for image in run1 run2 run3 run4 run5 run6 roi; do
  lta_convert --inlta other/reg_init.lta --outlta output/${image}_init.lta \
              --src output/$image.nii.gz --trg $SUBJECT/mri/orig.mgz --subject $SUBJECT

  bbregister --s $SUBJECT --bold --epi-mask         \
             --mov output/$image.nii.gz             \
             --init-reg output/${image}_init.lta    \
             --lta output/$image.lta
done

echo "CHECK 1: registration cost (first number). About 0.4-0.5 is good for these data, 1 is bad."
head output/*.mincost
echo "CHECK 2: do the surfaces follow the cortex? For example for run 1:"
echo "tkregisterfv --mov output/run1.nii.gz --reg output/run1.lta --surfs --sd $SUBJECTS_DIR"
