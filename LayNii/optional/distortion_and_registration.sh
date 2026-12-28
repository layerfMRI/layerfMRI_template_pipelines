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
#         anatomy/registered_{0GenericAffine.mat,1Warp.nii.gz}

cd "$(dirname "$0")/../.."

# mean VASO of the PA scan (volumes 3-9 are in steady state)
3dTstat -overwrite -mean -prefix anatomy/tmp_nulled.nii.gz data/S19_VASO_fMRI_PA_cbv_magnitude1.nii.gz'[3..9]'
3dTstat -overwrite -mean -prefix anatomy/tmp_bold.nii.gz   data/S20_VASO_fMRI_PA_bold_magnitude1.nii.gz'[3..9]'
3dcalc -overwrite -a anatomy/tmp_nulled.nii.gz -b anatomy/tmp_bold.nii.gz \
       -expr 'min(a/b,5)' -prefix anatomy/EPI_PA.nii.gz
3dcopy -overwrite output/structure.nii.gz anatomy/EPI_AP.nii.gz
# the slab is tilted, but the motion-corrected data have a header without the tilt
3drefit -duporigin anatomy/EPI_AP.nii.gz -deoblique anatomy/EPI_PA.nii.gz
rm anatomy/tmp_*

cd anatomy

# distortion field from the AP/PA pair, only along the phase-encoding direction
3dQwarp -overwrite -plusminus -pmNAMES Rev For -pblur 0.05 0.05 -blur -1 -1 \
        -noweight -minpatch 9 -noXdis -noZdis                               \
        -source EPI_AP.nii.gz -base EPI_PA.nii.gz -prefix blip_warp.nii
3dcalc -overwrite -a blip_warp_For.nii -b blip_warp_Rev.nii -expr 'mean(a,b)' -prefix EPI.nii

# registration: starts from the manual alignment, then rigid, then nonlinear
antsRegistration --verbose 1 --dimensionality 3 --float 0                         \
    --collapse-output-transforms 1 --interpolation BSpline[5]                     \
    --output [registered_,registered_Warped.nii.gz,registered_InverseWarped.nii.gz] \
    --use-histogram-matching 0 --winsorize-image-intensities [0.005,0.995]        \
    --initial-moving-transform initial_matrix.txt                                 \
    --transform Rigid[0.1]                                                        \
    --metric MI[T1.nii,EPI.nii,1,32,Regular,0.25]                                 \
    --convergence [1000x500x250x0,1e-6,10]                                        \
    --shrink-factors 12x8x4x2 --smoothing-sigmas 4x3x2x1vox                       \
    --transform SyN[0.1,3,0]                                                      \
    --metric MI[T1.nii,EPI.nii,1,32]                                              \
    --convergence [100x100x70x50x0,1e-6,10]                                       \
    --shrink-factors 10x6x4x2x1 --smoothing-sigmas 5x3x2x1x0vox

# the same two transforms can be applied to any activation map
antsApplyTransforms -d 3 --interpolation BSpline[5] -i EPI.nii -r T1.nii \
    -t registered_1Warp.nii.gz -t registered_0GenericAffine.mat -o registered_EPI.nii
