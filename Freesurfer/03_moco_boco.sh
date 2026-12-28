#!/bin/bash
# STEP 3: motion correction and BOLD correction of VASO (AFNI 3dvolreg via FreeSurfer, FSL)
#
# Input:  data/S*_AP_run*_{cbv,bold}_magnitude1.nii.gz   (200 volumes, TR 3.688 s)
#         cbv  = blood-nulled images (VASO that still contains BOLD contamination)
#         bold = not-nulled images (BOLD)
# Output: output/BOLD_run{1..6}.nii.gz
#         output/VASO_run{1..6}.nii.gz
#
# Each run is aligned to its own middle volume (volume 100). The movement BETWEEN the runs
# is about 6 mm, too much for 3dvolreg on this thin slab. It is handled in step 6, where
# each run gets its own registration to the anatomy.

source "$(dirname "$0")/setup.sh"
cd $SUBJECTS_DIR
mkdir -p output

for contrast in cbv bold; do
  for run in 1 2 3 4 5 6; do
    input=$(ls data/S*_AP_run${run}_${contrast}_*.nii.gz)

    # volume 0 is not in steady state: replace it with volume 1
    fslroi $input output/tmp_first 1 1
    fslroi $input output/tmp_rest  1 199
    fslmerge -tr output/tmp_run output/tmp_first output/tmp_rest 3.688

    mc-afni2 --i output/tmp_run.nii.gz --frame 100       \
             --o output/moco_${contrast}_$run.nii.gz     \
             --mcdat output/moco_${contrast}_$run.mcdat
  done
done

for run in 1 2 3 4 5 6; do
  # Each BOLD volume is acquired half a TR after its nulled partner.
  # Shift BOLD by half a TR, so that both refer to the same time points.
  slicetimer -i output/moco_bold_$run -o output/BOLD_run$run -r 3.688 --tglobal=-0.5

  # BOLD correction: VASO = nulled / BOLD
  # (x 1000 for convenient numbers; values above 5000 are noise outside the brain)
  fslmaths output/moco_cbv_$run -div output/BOLD_run$run -mul 1000 -max 0 -min 5000 output/VASO_run$run
done
rm output/tmp_*
