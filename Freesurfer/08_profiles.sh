#!/bin/bash
# STEP 8: layer profiles in the ROIs of the LayNii pipeline (FreeSurfer, FSL)
#
# Input:  rois/{rim,rim_slice_wise,rim_sulcus}.nii.gz   drawn for LayNii, label 3 = gray matter
#         output/surf/*.mgz
# Output: output/surf/rh.<rim>.mgz                      the ROI on the surface
#         profiles/<rim>_{BOLD,VASO}_{psc,zstat}.txt
#         columns: depth (1 = white, 11 = pial), mean, standard deviation, number of vertices
#         profiles/<rim>.png

source "$(dirname "$0")/setup.sh"
cd $SUBJECTS_DIR
mkdir -p profiles
hemi=rh   # all three ROIs are in the right hemisphere

for rim in rim rim_slice_wise rim_sulcus; do

  # The ROIs have 0.2 mm voxels on the same grid as the fMRI data, but some of the
  # files have a different origin in the header. rim_sulcus has the correct one.
  fslmaths rois/$rim -thr 3 -uthr 3 -bin output/tmp_gm
  fslcpgeom rois/rim_sulcus output/tmp_gm

  # 0.2 mm -> fMRI resolution: each voxel gets the fraction covered by the ROI
  mri_vol2vol --mov output/tmp_gm.nii.gz --targ output/roi.nii.gz \
              --regheader --fill-average --o output/$rim.nii.gz

  # fMRI space -> middle surface
  mri_vol2surf --mov output/$rim.nii.gz --reg output/roi.lta \
               --vsm output/roi_vsm.nii.gz --interp trilinear                 \
               --hemi $hemi --surf mid005 --o output/tmp_roi.mgz
  mri_binarize --i output/tmp_roi.mgz --min 0.5 --o output/surf/$hemi.$rim.mgz

  # average over the same vertices at each depth
  for map in BOLD_psc BOLD_zstat VASO_psc VASO_zstat; do
    rm -f profiles/${rim}_$map.txt
    for depth in 0 1 2 3 4 5 6 7 8 9 10; do
      surface=mid$(printf "%03d" $depth)
      mri_segstats --seg output/surf/$hemi.$rim.mgz --id 1       \
                   --i output/surf/$hemi.$map.$surface.mgz --sum output/tmp_stats.txt
      grep -v "#" output/tmp_stats.txt | awk -v d=$((depth + 1)) '{print d, $6, $7, $3}' \
           >> profiles/${rim}_$map.txt
    done
  done
  $PYTHON scripts/plot_profiles.py profiles/$rim
done
rm output/tmp_*
