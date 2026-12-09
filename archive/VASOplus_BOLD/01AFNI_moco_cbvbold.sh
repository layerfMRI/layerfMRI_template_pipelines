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
echo "starting file loop blood-nulled images (VASO with BOLD contamination)"

for filename in ./S*_cbv*.nii.gz
do
echo $filename
3dTstat -mean -prefix n_reference.nii.gz $filename'[3..5]'

3dAllineate                                                                  \
    -1Dmatrix_save  ALLIN_cbv_${cnt}.aff12.1D                                    \
    -cost           lpa                                                      \
    -prefix         moco_cbv_${cnt}.nii.gz                                 \
    -base           n_reference.nii.gz                                           \
    -source         $filename                                      \
    -weight         moma.nii.gz                                    \ 
    -warp           shift_rotate                                             \ 
    -final          wsinc5

cnt=$(($cnt+1))

done 



cnt=100
echo "starting file loop not-nulled images (clean BOLD images)"

for filename in ./S*_bold*.nii.gz
do
echo $filename
3dTstat -mean -prefix nn_reference.nii.gz $filename'[3..5]'

3dAllineate                                                                  \
    -1Dmatrix_save  ALLIN_bold_${cnt}.aff12.1D                                    \
    -cost           lpa                                                      \
    -prefix         moco_bold_${cnt}.nii.gz                                \
    -base           nn_reference.nii.gz                                           \
    -source         $filename                                     \
    -weight         moma.nii.gz                                      \
    -warp           shift_rotate                                             \
    -final          wsinc5

cnt=$(($cnt+1))

done 

