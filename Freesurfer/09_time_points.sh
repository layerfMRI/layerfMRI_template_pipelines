#!/bin/bash
# STEP 9: depth profiles at three time points of the response (FreeSurfer, FSL)
#
# No GLM: the time series of the ROI is read at each depth, the 12 trials are averaged, and the
# signal change is read from the response curve. The time points are used like three task conditions:
#   early  about 10 - 20 s after stimulus onset
#   late   about 20 - 30 s after stimulus onset
#   post   11 - 18 s after the end of the stimulus, post-stimulus undershoot
# Baseline: the last 7 s of the rest period.
#
# Input:  output/{BOLD,VASO}_run{1..6}.nii.gz, output/run{1..6}.lta, output/run{1..6}_vsm.nii.gz
#         rois/rh.rim_sulcus.label
# Output: statistics/time_course.tbl    columns: run contrast volume depth Value
#         statistics/time_points.tbl    columns: run contrast timepoint depth Value
#         Value = percent signal change. VASO is multiplied by -1. Depth 1 = white, 11 = pial

source "$(dirname "$0")/setup.sh"
cd $SUBJECTS_DIR
mkdir -p statistics output/time_points

# the 16 volumes of a trial (3.688 s each), counted from stimulus onset: first and last volume
early="3 5"
late="6 7"
post="11 12"
baseline="14 15"

time_course() {
  contrast=$1; run=$2
  tmp=output/time_points/${contrast}_run$run
  if [ $contrast = VASO ]; then sign=-1; else sign=1; fi

  # an uncompressed copy is faster to read 11 times
  FSLOUTPUTTYPE=NIFTI fslmaths output/${contrast}_run$run $tmp

  for depth in 0 1 2 3 4 5 6 7 8 9 10; do
    surface=mid$(printf "%03d" $depth)
    mri_vol2surf --mov $tmp.nii --reg output/run$run.lta --vsm output/run${run}_vsm.nii.gz \
                 --hemi rh --surf $surface --o $tmp.mgh

    # mean signal of the ROI in each volume
    mri_segstats --slabel $SUBJECT rh $SUBJECTS_DIR/rois/rh.rim_sulcus.label --id 1 \
                 --i $tmp.mgh --avgwf $tmp.txt --sum ${tmp}_sum.txt

    # average the 12 trials (the first stimulus starts at volume 8), then percent signal change
    awk -v run=R$run -v contrast=$contrast -v depth=$((depth + 1)) -v sign=$sign -v baseline="$baseline" '
      { signal[NR - 1] = $1 }
      END {
        split(baseline, b)
        for (v = 0; v < 16; v++) for (trial = 0; trial < 12; trial++) mean[v] += signal[8 + 16 * trial + v] / 12
        for (v = b[1]; v <= b[2]; v++) base += mean[v] / (b[2] - b[1] + 1)
        for (v = 0; v < 16; v++) print run, contrast, v, depth, sign * 100 * (mean[v] / base - 1)
      }' $tmp.txt >> $tmp.tbl
  done
  rm $tmp.nii $tmp.mgh
}

rm -f output/time_points/*
# Three runs at a time ("&" = in the background). With less than 16 GB memory remove the "&".
for contrast in BOLD VASO; do
  for run in 1 2 3 4 5 6; do
    time_course $contrast $run &
    if [ $run = 3 ]; then wait; fi
  done
  wait
done

echo "run contrast volume depth Value" > statistics/time_course.tbl
cat output/time_points/*.tbl >> statistics/time_course.tbl
rm -r output/time_points

# average the volumes of each time point
awk -v early="$early" -v late="$late" -v post="$post" '
  BEGIN { split(early, e); split(late, l); split(post, p); print "run contrast timepoint depth Value" }
  NR > 1 {
    t = ""
    if ($3 >= e[1] && $3 <= e[2]) t = "early"
    if ($3 >= l[1] && $3 <= l[2]) t = "late"
    if ($3 >= p[1] && $3 <= p[2]) t = "post"
    if (t != "") { key = $1 " " $2 " " t " " $4; sum[key] += $5; n[key]++; if (n[key] == 1) order[++k] = key }
  }
  END { for (i = 1; i <= k; i++) print order[i], sum[order[i]] / n[order[i]] }
' statistics/time_course.tbl > statistics/time_points.tbl
