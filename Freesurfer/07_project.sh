#!/bin/bash
# STEP 7: sample the activation maps on the 11 depth surfaces and average the runs (FreeSurfer)
#
# Input:  output/{BOLD,VASO}_run{1..6}_{psc,zstat}.nii.gz, output/run{1..6}.lta,
#         output/run{1..6}_vsm.nii.gz
# Output: output/surf/{lh,rh}.{BOLD,VASO}_{psc,zstat}.mid{000..010}.mgz
#
# The runs are averaged on the surface, where they are aligned with each other.
# The maps are interpolated only once.

source "$(dirname "$0")/setup.sh"
cd $SUBJECTS_DIR
mkdir -p output/surf

for map in BOLD_psc BOLD_zstat VASO_psc VASO_zstat; do
  contrast=${map%_*}    # BOLD or VASO
  stat=${map#*_}        # psc or zstat

  # percent signal change: mean of 6 runs. Combined z-value: sum / sqrt(6) = mean x 2.449
  if [ $stat = zstat ]; then factor=2.449; else factor=1; fi

  for hemi in lh rh; do
    for depth in 000 001 002 003 004 005 006 007 008 009 010; do
      for run in 1 2 3 4 5 6; do
        mri_vol2surf --mov output/${contrast}_run${run}_$stat.nii.gz --reg output/run$run.lta \
                     --vsm output/run${run}_vsm.nii.gz                                    \
                     --hemi $hemi --surf mid$depth --o output/surf/tmp_run$run.mgz
      done
      mri_concat output/surf/tmp_run?.mgz --mean --mul $factor \
                 --o output/surf/$hemi.$map.mid$depth.mgz
    done
  done
done
rm output/surf/tmp_*

echo "CHECK: activation on the inflated surface"
echo "freeview -f $SUBJECT/surf/rh.inflated:overlay=output/surf/rh.BOLD_zstat.mid005.mgz"
