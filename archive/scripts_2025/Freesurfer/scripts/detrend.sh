#!/bin/bash -p


Ntp=`fslnvols $1`

filename=$(echo $(basename $1))

stem=${filename/%.nii.gz/}

out=$(echo $(dirname $1))
tmp=${out}/.${stem}

mkdir -p ${tmp}



echo | awk "{for (i = 1; i <= ${Ntp}; i++) printf (\"1 \t %3d\n\", i);}"             - > ${tmp}/detrend_1st_order.con
echo | awk "{for (i = 1; i <= ${Ntp}; i++) printf (\"1 \t %3d \t %5d\n\", i, i^2);}" - > ${tmp}/detrend_2nd_order.con

echo  $1

fsl_glm -i $1 -d ${tmp}/detrend_1st_order.con -o ${tmp}/${stem}_detrend1_betas.nii.gz --out_res=${tmp}/${stem}_dt_dmean.nii.gz
fslmaths $1 -Tmean -add ${tmp}/${stem}_dt_dmean.nii.gz  ${out}/${stem}_dt.nii.gz


