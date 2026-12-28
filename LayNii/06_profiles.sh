#!/bin/bash
# STEP 6: average the activation within each layer (LayNii)
#
# Input:  output/scaled_*.nii.gz, output/<rim>_layers_equivol.nii.gz
# Output: profiles/<rim>_{BOLD,VASO}_{psc,tstat}.txt
#         columns: layer (1 = WM, 10 = CSF), mean, standard deviation, number of voxels
#         profiles/<rim>.png

cd "$(dirname "$0")/.."
mkdir -p profiles
PYTHON=~/miniconda3/bin/python3   # any Python with numpy and matplotlib

for rim in rim rim_slice_wise rim_sulcus; do
  for map in BOLD_psc BOLD_tstat VASO_psc VASO_tstat; do
    LN2_PROFILE -input  output/scaled_$map.nii.gz               \
                -layers output/${rim}_layers_equivol.nii.gz     \
                -output profiles/${rim}_$map.txt
  done
  $PYTHON scripts/plot_profiles.py profiles/$rim
done
