#!/bin/bash
# STEP 1: motion correction (AFNI)
#
# Input:  data/S*_AP_run*_{cbv,bold}_magnitude1.nii.gz   6 runs, 202 volumes each
#         cbv  = blood-nulled images (VASO that still contains BOLD contamination)
#         bold = not-nulled images (BOLD)
# Output: output/moma.nii.gz                             motion mask
#         output/moco_{cbv,bold}_{1..6}.nii.gz           200 volumes each
#         output/moco_{cbv,bold}_{1..6}.aff12.1D         motion matrices
#
# All runs are aligned to the beginning of run 1. Nulled and not-nulled images
# have different contrast, so each of them has its own reference.

cd "$(dirname "$0")/.."
mkdir -p output
export AFNI_NIFTI_TYPE_WARN=NO

# Motion mask: keep the brain, but exclude the 4 outermost voxels on every side.
# The slab edges would otherwise look like tissue borders to the algorithm.
3dAutomask -overwrite -peels 3 -dilate 2 -prefix output/tmp_brain.nii.gz \
           data/S*_AP_run*_bold_magnitude1.nii.gz
3dZeropad -overwrite -A -4 -P -4 -L -4 -R -4 -I -4 -S -4 \
          -prefix output/tmp_cropped.nii.gz output/tmp_brain.nii.gz
3dZeropad -overwrite -master output/tmp_brain.nii.gz \
          -prefix output/moma.nii.gz output/tmp_cropped.nii.gz
rm output/tmp_*

for contrast in bold cbv; do

  # reference: mean of volumes 3-5 of run 1 (steady state is reached by then)
  first_run=$(ls data/S*_AP_run1_${contrast}_magnitude1.nii.gz)
  3dTstat -overwrite -mean -prefix output/reference_${contrast}.nii.gz "$first_run[3..5]"

  for run in 1 2 3 4 5 6; do
    input=$(ls data/S*_AP_run${run}_${contrast}_magnitude1.nii.gz)
    moco=output/moco_${contrast}_${run}

    # Volume 0 is not in steady state: replace it with volume 1.
    # Volumes 200 and 201 are noise scans (for NORDIC): leave them out.
    3dTcat -overwrite -prefix $moco.nii.gz "$input[1]" "$input[1..199]"

    # rigid-body alignment (3 shifts + 3 rotations)
    3dAllineate -overwrite                          \
        -base           output/reference_${contrast}.nii.gz \
        -source         $moco.nii.gz                \
        -prefix         $moco.nii.gz                \
        -weight         output/moma.nii.gz          \
        -cost           lpa                         \
        -warp           shift_rotate                \
        -final          wsinc5                      \
        -1Dmatrix_save  $moco.aff12.1D
  done
done
