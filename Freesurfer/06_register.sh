#!/bin/bash
# STEP 6: registration of the fMRI data to the anatomy, with distortion correction (FreeSurfer)
#
# Input:  output/moco_bold_{1..6}.nii.gz, output/ap.nii.gz, output/ap_vsm.nii.gz
#         data/S09_VASO_fMRI_AP_run1_bold_magnitude1.nii.gz
#         other/reg_init.lta   approximate alignment. The anatomy is from another
#                              session, so the headers alone are not a good start.
# Output: output/run{1..6}.lta, output/run{1..6}_vsm.nii.gz
#              each run -> anatomy (6 parameters) and its shift map, used for BOLD and VASO
#         output/roi.lta, output/roi_vsm.nii.gz
#              the same for the space in which the LayNii ROIs were drawn
#
# The fMRI data are not resampled. The registrations are applied in steps 7 and 8.

source "$(dirname "$0")/setup.sh"
cd $SUBJECTS_DIR

# the volume each run was aligned to in step 3
for run in 1 2 3 4 5 6; do
  fslroi output/moco_bold_$run output/run$run 100 1
done
# the LayNii pipeline, and therefore the ROIs, are aligned to the beginning of run 1
fslroi data/S09_VASO_fMRI_AP_run1_bold_magnitude1 output/roi 4 1

for image in ap run1 run2 run3 run4 run5 run6 roi; do
  lta_convert --inlta other/reg_init.lta --outlta output/${image}_init.lta \
              --src output/$image.nii.gz --trg $SUBJECT/mri/orig.mgz --subject $SUBJECT

  if [ $image != ap ]; then
    # The distortion moves with the head: first register without distortion correction,
    # then use this to move the shift map from the AP scan to the head position of this run.
    bbregister --s $SUBJECT --bold --epi-mask --mov output/$image.nii.gz \
               --init-reg output/${image}_init.lta --lta output/${image}_rigid.lta
    mri_concatenate_lta -invert2 output/ap.lta output/${image}_rigid.lta output/ap_to_$image.lta
    mri_vol2vol --mov output/ap_vsm.nii.gz --targ output/$image.nii.gz \
                --lta output/ap_to_$image.lta --o output/${image}_vsm.nii.gz
    cp output/${image}_rigid.lta output/${image}_init.lta
  fi

  # registration with distortion correction
  bbregister --s $SUBJECT --bold --epi-mask --mov output/$image.nii.gz \
             --init-reg output/${image}_init.lta --vsm output/${image}_vsm.nii.gz \
             --lta output/$image.lta
done

echo "CHECK 1: registration cost (first number). About 0.4 is good for these data, 1 is bad."
echo "The files without 'rigid' in the name include the distortion correction and should be lower."
head output/*.mincost
echo "CHECK 2: do the surfaces follow the cortex? For example for run 1 (shown without distortion correction):"
echo "tkregisterfv --mov output/run1.nii.gz --reg output/run1.lta --surfs --sd $SUBJECTS_DIR"
