#!/bin/bash
# This set of commands performs motion correction for a set of fucntional runs.
# It is assumed that all fMRI runs are BOLD runns and that they have a naming 
# convention as generated fromt he dcm to nii conversion in other folders
# in this example pipeline. namely starting with S_sequence number with _bold_ 
# and in file type nii.gz

# This scrips can be execurted in the folder of all the files without an argument
# with ./01_moco_across_runs.sh

# The output of this script will be a series of files with the prefix moco_*

# This script is based on AFNI and LayNii

# this section makes images compatible with oblique slices. It preserves the
# origin of the slab, so it will overlap with the structural data. 
# This step is not really needed, but it will later alignemnt easier
# This step requires ANFI version 25 or later
for filename in ./S*_bold*.nii.gz
do
adjunct_deob_around_origin \
    -input ${filename}     \
    -prefix ${filename}    \
    -overwrite
done

# This section generates a mask for the motion correction. The purpose
# of this is to exclude slab borders that might confuse the motion
# correction algorithm as tissue borders

3dAutomask -overwrite -prefix moma.nii.gz -peels 3 -dilate 2 S*_bold*.nii.gz

3dZeropad                                                                    \
    -A          -4                                                           \
    -P          -4                                                           \
    -I          -4                                                           \
    -S          -4                                                           \
    -R          -4                                                           \
    -L          -4                                                           \
    -overwrite                                                               \
    -prefix     _tmp_AAA.nii.gz                                              \
    moma.nii.gz

3dcalc                                                                       \
    -overwrite                                                               \
    -a          _tmp_AAA.nii.gz                                              \
    -expr       '100*a'                                                      \
    -prefix     _tmp_BBB.nii.gz                                              \
    -datum      short

3dZeropad                                                                    \
    -overwrite                                                               \
    -master     moma.nii.gz                                                  \
    -prefix     _tmp_CCC.nii.gz                                              \
    _tmp_BBB.nii.gz

3dmerge                                                                      \
    -overwrite                                                               \
    -1blur_sigma  3                                                          \
    -prefix       weight_gauss_tmp_.nii.gz _tmp_CCC.nii.gz

3dcalc                                                                       \
    -overwrite                                                               \
    -a          moma.nii.gz                                                  \
    -b          weight_gauss_tmp_.nii.gz                                     \
    -expr       'step(b-55)-0*a'                                             \
    -prefix     moma.nii.gz

\rm _tmp_*

# starting motion correction

idx=100
echo "starting file loop across runs of BOLD"

for filename in ./S*_bold*.nii.gz
do
    echo $filename
    3dTstat -mean -prefix reference.nii.gz $filename'[3..5]'

    3dAllineate                                                              \
        -1Dmatrix_save  ALLIN_bold_${idx}.aff12.1D                           \
        -cost           lpa                                                  \
        -prefix         moco_bold_${idx}.nii.gz                              \
        -base           reference.nii.gz                                     \
        -source         $filename                                            \
        -weight         moma.nii.gz                                          \
        -warp           shift_rotate                                         \
        -final          wsinc5

    idx=$(($idx+1))

done 

# In case you have mutiple runs with identical taks timing, you can
# average them here.
3dmean -overwrite -prefix moco_bold.nii.gz moco_bold_*.nii.gz

# Removing noise scans at the end of the runs. The purpose of these
# noise scans is related to potential applications of NORIC.
NumVol=`3dinfo -nv moco_bold.nii.gz`
NumVolm3=`ccalc -form int "$NumVol - 3"`
echo "$NumVol -> minus 3 -> $NumVolm3"
3dcalc                                                                       \
    -overwrite                                                               \
    -a          moco_bold.nii.gz"[0..${NumVolm3}]"                           \
    -expr       'a'                                                          \
    -prefix     BOLD.nii.gz

# adjust TR in header, because 3D-EPI header that follows COBIDAS
# definition of TR is not meaningfull for fMRI
3drefit -TR 3.688 BOLD.nii.gz

# FOR QA later 
LN_SKEW -input BOLD.nii.gz
LN_TRIAL -input BOLD.nii.gz -trialdur 32

## repeat this for each run
# idx=100
#    for filename in ./moco_bold_*.nii.gz
# do

#NumVol=`3dinfo -nv moco_bold.nii.gz`
##3dcalc                                                                     \
#    -overwrite                                                              \
#    -prefix     BOLD_${idx}.nii.gz                                          \
#    -a          moco_bold_${idx}.nii.gz'[0..'`expr $NumVol                  \
#    -           3`']'                                                       \
#    -expr       'a'
#3drefit -TR 3.688 BOLD_${idx}.nii.gz

#idx=$(($idx+1))
#done

