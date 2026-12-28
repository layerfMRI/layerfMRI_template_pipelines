#!/bin/bash
# OPTIONAL: how the ROI was moved from the LayNii pipeline to the surface (FreeSurfer, FSL)
#
# ALREADY DONE: the result is rois/rh.rim_sulcus.label. You need this script only for
# a new ROI, or after a new recon-all (the vertex numbers are then different).
# Run steps 5 and 6 first.
#
# Input:  rois/rim_sulcus.nii.gz    drawn on the fMRI data (0.2 mm grid), label 3 = gray matter
#         data/S09                  the LayNii pipeline aligns all runs to the beginning of run 1,
#                                   so the ROI is in the space of volume 4 of this run
# Output: output/rh.rim_sulcus.label    copy it to rois/ to use it in step 8

source "$(dirname "$0")/setup.sh"
cd $SUBJECTS_DIR

# registration of the ROI space to the anatomy: the same commands as in step 6
fslroi data/S09_VASO_fMRI_AP_run1_bold_magnitude1 output/roi 4 1
bbregister --s $SUBJECT --bold --epi-mask --mov output/roi.nii.gz \
           --init-reg output/run1.lta --lta output/roi_rigid.lta
mri_concatenate_lta -invert2 output/ap.lta output/roi_rigid.lta output/ap_to_roi.lta
mri_vol2vol --mov output/ap_vsm.nii.gz --targ output/roi.nii.gz \
            --lta output/ap_to_roi.lta --o output/roi_vsm.nii.gz
bbregister --s $SUBJECT --bold --epi-mask --mov output/roi.nii.gz \
           --init-reg output/roi_rigid.lta --vsm output/roi_vsm.nii.gz --lta output/roi.lta

# 0.2 mm -> fMRI resolution: each voxel gets the fraction covered by the ROI
fslmaths rois/rim_sulcus -thr 3 -uthr 3 -bin output/tmp_gm
mri_vol2vol --mov output/tmp_gm.nii.gz --targ output/roi.nii.gz \
            --regheader --fill-average --o output/rim_sulcus.nii.gz

# fMRI space -> middle surface; keep vertices with at least 50 % coverage
mri_vol2surf --mov output/rim_sulcus.nii.gz --reg output/roi.lta --vsm output/roi_vsm.nii.gz \
             --interp trilinear --hemi rh --surf mid005 --o output/tmp_roi.mgz
mri_binarize --i output/tmp_roi.mgz --min 0.5 --o output/tmp_mask.mgz
mri_cor2label --i output/tmp_mask.mgz --surf $SUBJECT rh --id 1 --l output/rh.rim_sulcus.label
rm output/tmp_*
