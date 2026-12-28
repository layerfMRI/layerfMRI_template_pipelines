#!/bin/bash
# STEP 5: compute cortical layers from the hand-drawn rim (LayNii)
#
# Input:  rois/rim_sulcus.nii.gz    1 = border to CSF, 2 = border to white matter, 3 = gray matter
# Output: output/rim_sulcus_layers_equivol.nii.gz    10 layers, 1 = WM side, 10 = CSF side
#         output/rim_sulcus_layers_equidist.nii.gz and further LN2_LAYERS outputs

cd "$(dirname "$0")/.."

LN2_LAYERS -rim rois/rim_sulcus.nii.gz -nr_layers 10 -equivol -output output/rim_sulcus.nii.gz
