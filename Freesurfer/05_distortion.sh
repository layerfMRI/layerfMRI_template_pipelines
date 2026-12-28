#!/bin/bash
# STEP 5: measure the EPI distortion with a pair of AP and PA scans (FSL topup)
#
# Input:  data/S17 (run 3, AP), data/S20 (same protocol, PA), acquired one after the other
# Output: output/ap.nii.gz      mean of the last 10 volumes of run 3
#         output/ap_vsm.nii.gz  shift map: distortion in voxels along the AP direction
#         output/undistorted.nii.gz   the AP and PA image after correction (they should look the same)
#
# The fMRI data are not resampled. The shift map is applied in steps 6 and 7.
# topup also estimates the head motion between the two scans, so that motion is not
# mistaken for distortion.

source "$(dirname "$0")/setup.sh"
cd $SUBJECTS_DIR

fslroi data/S17_VASO_fMRI_AP_run3_bold_magnitude1 output/ap 190 10
fslroi data/S20_VASO_fMRI_PA_bold_magnitude1      output/pa 3 7      # steady state
fslmaths output/ap -Tmean output/ap
fslmaths output/pa -Tmean output/pa
fslcpgeom output/ap output/pa
fslmerge -t output/ap_pa output/ap output/pa

# phase-encoding direction (AP, PA) and total readout time: 0.28 ms x 223 = 0.0624 s
echo "0  1 0 0.0624"  > output/acquisition.txt
echo "0 -1 0 0.0624" >> output/acquisition.txt

topup --imain=output/ap_pa --datain=output/acquisition.txt --config=b02b0.cnf \
      --out=output/topup --fout=output/field --iout=output/undistorted

# field in Hz x readout time in s = shift in voxels
fslmaths output/field -mul 0.0624 output/ap_vsm
