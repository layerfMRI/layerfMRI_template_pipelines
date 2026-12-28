#!/bin/bash
# STEP 7: one layer profile per run, as input for the group statistics (AFNI + LayNii)
#
# Same processing as steps 2, 3, 4 and 6, but for each run separately.
#
# Input:  output/moco_{cbv,bold}_{1..6}.nii.gz, output/rim_sulcus_layers_equivol.nii.gz
# Output: statistics/profiles.tbl    columns: run layer Value Condition
#         Value = percent signal change, Condition = 1 (BOLD) or -1 (VASO)

cd "$(dirname "$0")/.."
mkdir -p statistics output/per_run
onsets="1D: 29.50 88.51 147.52 206.53 265.54 324.54 383.55 442.56 501.57 560.58 619.58 678.59"
table=statistics/profiles.tbl
echo "run layer Value Condition" > $table

for run in 1 2 3 4 5 6; do
  out=output/per_run/run$run

  # temporal upsampling, BOLD delay and BOLD correction (see step 2)
  3dUpsample -overwrite -datum short -n 2 -prefix ${out}_Nulled.nii.gz -input output/moco_cbv_$run.nii.gz
  3dUpsample -overwrite -datum short -n 2 -prefix ${out}_tmp.nii.gz    -input output/moco_bold_$run.nii.gz
  3dTcat -overwrite -prefix ${out}_BOLD.nii.gz ${out}_tmp.nii.gz'[0]' ${out}_tmp.nii.gz'[0..398]'
  LN_BOCO -Nulled ${out}_Nulled.nii.gz -BOLD ${out}_BOLD.nii.gz -output ${out}.nii.gz
  mv ${out}_VASO_LN.nii.gz ${out}_VASO.nii.gz
  3drefit -TR 1.844 ${out}_BOLD.nii.gz
  3drefit -TR 1.844 ${out}_VASO.nii.gz

  for contrast in BOLD VASO; do
    if [ $contrast = VASO ]; then sign=-1; else sign=1; fi

    # GLM and percent signal change (see step 3)
    3dDeconvolve -overwrite -jobs 8 -input ${out}_$contrast.nii.gz -polort a           \
        -num_stimts 1 -stim_times 1 "$onsets" 'UBLOCK(29.5,1)' -stim_label 1 Task      \
        -x1D ${out}_design -bucket ${out}_stats.nii.gz
    3dTstat -overwrite -mean -prefix ${out}_mean.nii.gz ${out}_$contrast.nii.gz
    3dcalc -overwrite -a ${out}_stats.nii.gz'[1]' -b ${out}_mean.nii.gz \
           -expr "$sign*100*a/b" -prefix ${out}_psc.nii.gz

    # upsampling and layer profile (see steps 4 and 6)
    3dresample -overwrite -dxyz 0.2 0.2 0.2 -rmode Cu \
               -prefix ${out}_scaled.nii.gz -input ${out}_psc.nii.gz
    LN2_PROFILE -input ${out}_scaled.nii.gz -layers output/rim_sulcus_layers_equivol.nii.gz \
                -output ${out}_$contrast.txt
    awk -v run=R$run -v s=$sign '{print run, $1, $2, s}' ${out}_$contrast.txt >> $table
  done
  rm ${out}*.nii.gz
done
