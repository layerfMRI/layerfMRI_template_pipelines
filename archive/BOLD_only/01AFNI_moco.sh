#!/bin/bash


#This section generates a mask for the motion correction. The purpose of this is to exclude slab borders that might confuse the motion correction algorithm as tissue borders
3dAutomask -overwrite -prefix moma.nii.gz -peels 3 -dilate 2 S*_bold*.nii.gz

3dZeropad -A -4 -P -4 -I -4 -S -4 -R -4 -L -4 \
    -overwrite                                \
    -prefix _tmp_AAA.nii.gz                   \
      moma.nii.gz

3dcalc                           \
    -overwrite                   \
    -a           _tmp_AAA.nii.gz \
    -expr        '100*a'           \
    -prefix      _tmp_BBB.nii.gz \
    -datum       short

3dZeropad                                     \
    -overwrite                                \
    -master         moma.nii.gz       \
    -prefix         _tmp_CCC.nii.gz           \
    _tmp_BBB.nii.gz 

3dmerge                                       \
    -overwrite                                \
    -1blur_sigma    3                         \
    -prefix         weight_gauss_tmp_.nii.gz       \
    _tmp_CCC.nii.gz

3dcalc -overwrite -a moma.nii.gz -b weight_gauss_tmp_.nii.gz -expr 'step(b-55)-0*a' -prefix moma.nii.gz

rm *_tmp_*

#starting motion correction



cnt=100
echo "starting file loop across runs of BOLD"

for filename in ./S*_bold*.nii.gz
do
echo $filename
3dTstat -mean -prefix reference.nii.gz $filename'[3..5]'

3dAllineate                                                                  \
    -1Dmatrix_save  ALLIN_bold_${cnt}.aff12.1D                                    \
    -cost           lpa                                                      \
    -prefix         moco_bold_${cnt}.nii.gz                                \
    -base           reference.nii.gz                                           \
    -source         $filename                                     \
    -weight         moma.nii.gz                                      \
    -warp           shift_rotate                                             \
    -final          wsinc5

cnt=$(($cnt+1))

done 


# In case you have mutiple runs with identical taks timing, you can average them here. 
3dmean -overwrite -prefix moco_bold.nii.gz moco_bold_*.nii.gz

#Removing noise scans at the end of the runs. The purpose of these noise scans is related to potential applications of NORIC.
NumVol=`3dinfo -nv moco_bold.nii.gz`
echo $NumVol
3dcalc -overwrite -prefix BOLD.nii.gz -a  moco_bold.nii.gz'[0..'`expr $NumVol - 3`']'  -expr 'a' 

# adjust TR in header, because 3D-EPI header that follows COBIDAS definition of TR is not meaningfull for fMRI
3drefit -TR 3.688 BOLD.nii.gz

# FOR QA later 
LN_SKEW -input BOLD.nii.gz
LN_TRIAL -input BOLD.nii -trialdur 32

