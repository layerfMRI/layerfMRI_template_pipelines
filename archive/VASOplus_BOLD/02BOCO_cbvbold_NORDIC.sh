#!/bin/bash

echo "Starting now with BOLD correction. I expect files to follow the naming convention of moco_bold_*.nii"

# In case you have mutiple runs with identical taks timing, you can average them here. 
3dmean -overwrite -prefix moco_bold.nii.gz moco_bold_*.nii.gz
3dmean -overwrite -prefix moco_cbv.nii.gz  moco_cbv_*.nii.gz 

#Removing noise scans at the end of the runs. The purpose of these noise scans is related to potential applications of NORIC.
NumVol=`3dinfo -nv moco_bold.nii.gz`
echo $NumVol
3dcalc -overwrite -prefix BOLD.nii.gz -a  moco_bold.nii.gz'[0..'`expr $NumVol - 3`']'  -expr 'a' 
3dcalc -overwrite -prefix Nulled.nii.gz  -a  moco_cbv.nii.gz'[0..'`expr $NumVol - 3`']'  -expr 'a' 

# upsample in time for BOCO
3dUpsample -overwrite -datum short -prefix Nulled_intemp.nii.gz -n 2 -input Nulled.nii.gz
3dUpsample -overwrite -datum short -prefix BOLD_intemp.nii.gz -n 2 -input BOLD.nii.gz

# remove Shift BOLD so that itmatches the timing with VASO 
NumVol=`3dinfo -nv BOLD_intemp.nii.gz`
echo $NumVol
3dTcat -overwrite -prefix BOLD_intemp.nii.gz BOLD_intemp.nii.gz'[0]' BOLD_intemp.nii.gz'[0..'`expr $NumVol - 2`']'

# perform BOCO with VASO image first
LN_BOCO -Nulled Nulled_intemp.nii.gz -BOLD  BOLD_intemp.nii.gz
mv VASO_LN.nii VASO_intemp.nii.gz

LN_TRIAL -input BOLD_intemp.nii -trialdur 32
LN_TRIAL -input VASO_intemp.nii -trialdur 32

# mean VASO for later use of registration from combination
3dTstat -overwrite -mean -prefix VASO.Mean.nii.gz VASO_intemp.nii.gz'[1..$]'
# Removing the noise outside the brain from division zero by zero
LN_MP2RAGE_DNOISE -INV1 mean_nulled.nii.gz -INV2 mean_notnulled.nii.gz -UNI VASO.Mean.nii.gz -beta 10

# adjust TR in header, because 3D-EPI header that follows COBIDAS definition of TR is not meaningfull for fMRI
3drefit -TR 1.844 BOLD_intemp.nii.gz
3drefit -TR 1.844 VASO_intemp.nii.gz

# FOR QA later 
LN_SKEW -input BOLD_intemp.nii.gz
LN_SKEW -input VASO_intemp.nii.gz

echo "BOCO done"
