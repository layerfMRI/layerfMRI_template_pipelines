#!/bin/bash
# STEP 6: average the activation within each layer (LayNii, AFNI)
#
# Input:  output/scaled_*.nii.gz, output/rim_sulcus_layers_equivol.nii.gz
# Output: profiles/rim_sulcus_{BOLD,VASO}_{psc,tstat}.txt
#         columns: layer (1 = WM, 10 = CSF), mean, standard deviation, number of voxels
#         profiles/rim_sulcus_{psc,tstat}.jpg

cd "$(dirname "$0")/.."
mkdir -p profiles

for map in BOLD_psc BOLD_tstat VASO_psc VASO_tstat; do
  LN2_PROFILE -input  output/scaled_$map.nii.gz                   \
              -layers output/rim_sulcus_layers_equivol.nii.gz     \
              -output profiles/rim_sulcus_$map.txt
done

# plots: BOLD and VASO in one graph ([0] = layer number, [1] = mean)
for stat in psc tstat; do
  if [ $stat = psc ]; then label='signal change (%)'; else label='t-value'; fi
  1dplot -one -thick -x profiles/rim_sulcus_BOLD_$stat.txt'[0]' -xaxis 1:10:9:1    \
         -ynames BOLD VASO -title 'V1 sulcus' -ylabel "$label"                     \
         -xlabel 'layer (1 = white matter, 10 = CSF)'                              \
         -jpgs 1000 profiles/rim_sulcus_$stat.jpg                                  \
         profiles/rim_sulcus_BOLD_$stat.txt'[1]' profiles/rim_sulcus_VASO_$stat.txt'[1]'
done
