#!/bin/bash
# OPTIONAL: smoothing within the cortical depth, for display and ROI definition (FreeSurfer)
#
# Input:  output/surf/{lh,rh}.{BOLD,VASO}_zstat.mid005.mgz
# Output: output/surf/{lh,rh}.{BOLD,VASO}_zstat.mid005.smooth.mgz
#
# Averages neighbouring vertices of the middle surface, without mixing depths.
# Blazejewska et al., 2019, NeuroImage 189:601-614

source "$(dirname "$0")/setup.sh"
cd $SUBJECTS_DIR

for map in BOLD_zstat VASO_zstat; do
  for hemi in lh rh; do
    mris_smooth_intracortical                                                          \
        --surf_dir    $SUBJECTS_DIR/$SUBJECT/surf  --surf_name    $hemi.mid005          \
        --overlay_dir $SUBJECTS_DIR/output/surf    --overlay_name $hemi.$map.mid005.mgz \
        --output_dir  $SUBJECTS_DIR/output/surf    --output_name  $hemi.$map.mid005.smooth.mgz \
        --tan-size 1 --tan-weights distance
  done
done
