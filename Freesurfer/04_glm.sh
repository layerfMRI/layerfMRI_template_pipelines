#!/bin/bash
# STEP 4: activation maps of each run (FSL)
#
# Input:  output/{BOLD,VASO}_run{1..6}.nii.gz
#         other/design.fsf   FEAT settings (no smoothing, high-pass 40 s)
#         other/design.txt   block timing: onset, duration, 1 = checkerboard / 0 = rest
# Output: output/{BOLD,VASO}_run{1..6}.feat           the GLM (see report.html inside)
#         output/{BOLD,VASO}_run{1..6}_psc.nii.gz     percent signal change
#         output/{BOLD,VASO}_run{1..6}_zstat.nii.gz   z-values
#
# VASO signal goes DOWN with activation. The VASO maps are multiplied by -1,
# so that activation is positive in all output maps.

source "$(dirname "$0")/setup.sh"
cd $SUBJECTS_DIR

for contrast in BOLD VASO; do
  # FEAT ignores voxels below a threshold (in % of the intensity range). For VASO it must be 0:
  # gray matter is dark compared with the noise outside the brain and would be removed.
  if [ $contrast = VASO ]; then sign=-1; threshold=0; else sign=1; threshold=10; fi

  # Three runs at a time ("&" = in the background). With less than 32 GB memory remove the "&".
  for run in 1 2 3 4 5 6; do
    name=$SUBJECTS_DIR/output/${contrast}_run$run
    rm -rf $name.feat
    sed -e "s|INPUT|$name|" -e "s|OUTPUT|$name.feat|" \
        -e "s|TIMING|$SUBJECTS_DIR/other/design.txt|" -e "s|THRESHOLD|$threshold|" other/design.fsf > $name.fsf
    feat $name.fsf &
    if [ $run = 3 ]; then wait; fi
  done
  wait

  # percent signal change = effect / mean signal
  for run in 1 2 3 4 5 6; do
    name=output/${contrast}_run$run
    fslmaths $name.feat/stats/cope1  -div $name.feat/mean_func -mul 100 -mul $sign ${name}_psc
    fslmaths $name.feat/stats/zstat1 -mul $sign ${name}_zstat
  done
done
