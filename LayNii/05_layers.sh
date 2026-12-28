#!/bin/bash
# STEP 5: compute cortical layers from the rim files (LayNii)
#
# Input:  rois/{rim,rim_slice_wise,rim_sulcus}.nii.gz
# Output: output/<rim>_layers_equivol.nii.gz   10 layers, 1 = WM side, 10 = CSF side
#         output/<rim>_layers_equidist.nii.gz and further LN2_LAYERS outputs

cd "$(dirname "$0")/.."

for rim in rim rim_slice_wise rim_sulcus; do
  LN2_LAYERS -rim rois/$rim.nii.gz -nr_layers 10 -equivol -output output/$rim.nii.gz
done
