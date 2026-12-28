#!/bin/bash
# STEP 4: spatial upsampling to 0.2 mm (AFNI)
#
# Input:  output/structure.nii.gz, output/{BOLD,VASO}_{psc,tstat}.nii.gz
# Output: output/scaled_*.nii.gz   (900 x 892 x 96 voxels)
#
# The finer grid allows smooth layers and reduces partial volume errors:
# https://layerfmri.com/2019/02/22/how-many-layers-should-i-reconstruct/

cd "$(dirname "$0")/.."

for map in structure BOLD_psc BOLD_tstat VASO_psc VASO_tstat; do
  3dresample -overwrite -dxyz 0.2 0.2 0.2 -rmode Cu \
             -prefix output/scaled_$map.nii.gz -input output/$map.nii.gz
done

# MANUAL STEP (already done, see rois/rim_sulcus.nii.gz): draw the rim in ITK-SNAP on
# output/scaled_structure.nii.gz with these labels:
#   1 = border to CSF,  2 = border to white matter,  3 = gray matter
