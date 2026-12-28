#!/bin/bash
# OPTIONAL: distortion correction and registration to the whole-brain T1 (AFNI, ANTs)
#
# Not needed for the layer profiles: the ROIs are drawn on the fMRI data itself.
#
# Input:  output/structure.nii.gz                        mean VASO, AP phase encoding
#         data/S19 (nulled), data/S20 (not nulled)       same protocol, PA phase encoding
#         anatomy/T1.nii                                 0.75 mm MPRAGE
#         anatomy/initial_matrix.txt                     manual alignment (ITK-SNAP)
#         output/moma.nii.gz                             mask from step 1
# Output: anatomy/EPI.nii                                undistorted mean VASO
#         anatomy/registered_EPI.nii                     the same, in T1 space

cd "$(dirname "$0")/../.."

# mean VASO of the PA scan (volumes 3-9 are in steady state)
3dTstat -overwrite -mean -prefix anatomy/tmp_nulled.nii.gz data/S19_VASO_fMRI_PA_cbv_magnitude1.nii.gz'[3..9]'
3dTstat -overwrite -mean -prefix anatomy/tmp_bold.nii.gz   data/S20_VASO_fMRI_PA_bold_magnitude1.nii.gz'[3..9]'
3dcalc -overwrite -a anatomy/tmp_nulled.nii.gz -b anatomy/tmp_bold.nii.gz \
       -expr 'min(a/b,5)' -prefix anatomy/EPI_PA.nii.gz
3dcopy -overwrite output/structure.nii.gz anatomy/EPI_AP.nii.gz
# the slab is tilted, but the motion-corrected data have a header without the tilt
3drefit -duporigin anatomy/EPI_AP.nii.gz -deoblique anatomy/EPI_PA.nii.gz
# The head moved by about 5 mm between run 1 and the PA scan. Align the two images first,
# otherwise this motion is mistaken for distortion.
3dAllineate -overwrite -base anatomy/EPI_AP.nii.gz -source anatomy/EPI_PA.nii.gz \
            -prefix anatomy/EPI_PA.nii.gz -weight output/moma.nii.gz             \
            -cost lpa -warp shift_rotate -final wsinc5
rm anatomy/tmp_*

cd anatomy

# distortion field from the AP/PA pair, only along the phase-encoding direction
3dQwarp -overwrite -plusminus -pmNAMES Rev For -pblur 0.05 0.05 -blur -1 -1 \
        -noweight -minpatch 9 -noXdis -noZdis                               \
        -source EPI_AP.nii.gz -base EPI_PA.nii.gz -prefix blip_warp.nii
3dcalc -overwrite -a blip_warp_For.nii -b blip_warp_Rev.nii -expr 'mean(a,b)' -prefix EPI.nii

# Registration to the T1 with the manual alignment from ITK-SNAP.
# The same command works for any activation map: replace EPI.nii.
antsApplyTransforms -d 3 --interpolation BSpline[5] -i EPI.nii -r T1.nii \
                    -t initial_matrix.txt -o registered_EPI.nii

# There is no automatic refinement here. We tested antsRegistration (rigid and SyN, mutual
# information, with and without brain mask): each version moved this thin slab AWAY from the
# correct position. Share of cortex with the expected gray/white contrast: manual 89 %,
# automatic 66 to 81 %. The 2025 version is in archive/scripts_2025/Alignment/.
