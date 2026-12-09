#!/bin/bash


echo "It starts now"

# this is a block design of 29.5s onn vs. 29.5s off. The timing is matched to 16 TRs per block. The experiment starts with rest.
# The onset times are redived as 3.688 (TR in s) x ( 8 + N x 16 )
3dDeconvolve -overwrite -jobs 16 -polort a -input $1 \
             -num_stimts 1 \
             -TR_times 3 \
             -stim_times 1 '1D: 29.5 88.51 147.52 206.53 265.54 324.54 383.55 442.560 501.56 650.58 619.59 678.59' 'UBLOCK(29.5,1)' -stim_label 1 Task \
             -tout \
             -x1D MODEL_wm \
             -iresp 1 HRF_$1 \
             -bucket STATS_$1

echo "GLM done" 

#Estraxting activation estimated as single volumes so it can be opened in viewers asside of AFNI
3dcalc -a HRF_$1'[1]'  -expr 'a' -prefix 1_HRF_$1 -overwrite 
3dcalc -a HRF_$1'[1]'  -expr '-1*a' -prefix 1_HRF_NEG_$1 -overwrite 
3dcalc -a STATS_$1'[0]'  -expr 'a' -prefix 0_STATS_$1 -overwrite 
3dcalc -a STATS_$1'[1]'  -expr '-1*a' -prefix 1_STATS_NEG_$1 -overwrite 
3dcalc -a STATS_$1'[2]'  -expr '-1*a' -prefix 2_STATS_NEG_$1 -overwrite 
3dcalc -a STATS_$1'[2]'  -expr 'a' -prefix 2_STATS_$1 -overwrite 

3dTstat -mean -overwrite -prefix mean.nii $1
3dcalc -a mean.nii -b 1_HRF_$1      -expr 'b/a*100' -prefix 1_HRF_percent_$1 -overwrite 
3dcalc -a mean.nii -b 1_HRF_NEG_$1 -expr 'b/a*100' -prefix 1_HRF_NEG_percent_$1 -overwrite 

rm mean.nii
