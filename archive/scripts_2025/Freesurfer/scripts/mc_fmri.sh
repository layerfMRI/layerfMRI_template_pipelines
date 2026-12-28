#!/bin/bash -p

# input: $1 fMRI file

orig=$1

echo ${orig}

# motion correction to the center frame
mc=${orig/%.nii.gz/_mc}
N=`mri_info --nframes ${orig} | tail -1`;
middle=$(( ${N} / 2 ))
mc-afni2 --frame $middle --i ${orig} --o ${mc}.nii.gz --mcdat ${mc}.mcdat;

#save middle frame
mf=${orig/%.nii.gz/_${middle}frame}
fslroi $orig $mf.nii.gz $middle 1





