#!/bin/bash
# STEP 9: layer profiles at three time points of the response (AFNI + LayNii)
#
# Same data as in step 7, but without a GLM: the 12 trials are averaged, and the signal change
# is read from the response curve. The time points are used like three task conditions:
#   early  10 - 20 s after stimulus onset
#   late   20 - 30 s after stimulus onset
#   post   11 - 18 s after the end of the stimulus, post-stimulus undershoot
# Baseline: the last 7 s of the rest period.
#
# Input:  output/moco_{cbv,bold}_{1..6}.nii.gz, output/rim_sulcus_layers_equivol.nii.gz
# Output: statistics/time_course.tbl    columns: run contrast volume layer Value
#         statistics/time_points.tbl    columns: run contrast timepoint layer Value
#         statistics/time_windows.txt   first and last volume of each time point
#         Value = percent signal change. VASO is multiplied by -1.

cd "$(dirname "$0")/.."
mkdir -p statistics output/time_points
out=output/time_points

# the 32 volumes of a trial (1.844 s each), counted from stimulus onset
early="5 10"
late="11 15"
post="22 25"
baseline="28 31"

# Only the surroundings of the ROI are needed. A small box makes this step fast.
3dcopy -overwrite output/rim_sulcus_layers_equivol.nii.gz $out/layers.nii.gz
3drefit -duporigin output/scaled_structure.nii.gz $out/layers.nii.gz    # LayNii changes the origin
3dAutobox -overwrite -npad 5 -prefix $out/layers_box.nii.gz -input $out/layers.nii.gz
3dresample -overwrite -master output/BOLD_mean.nii.gz -rmode NN \
           -prefix $out/roi.nii.gz -input $out/layers.nii.gz
3dAutobox -overwrite -npad 4 -prefix $out/roi_box.nii.gz -input $out/roi.nii.gz

echo "run contrast volume layer Value" > statistics/time_course.tbl
for run in 1 2 3 4 5 6; do
  for contrast in cbv bold; do
    3dresample -overwrite -master $out/roi_box.nii.gz -rmode NN \
               -prefix $out/$contrast.nii.gz -input output/moco_${contrast}_$run.nii.gz
    3dUpsample -overwrite -datum short -n 2 -prefix $out/${contrast}_up.nii.gz -input $out/$contrast.nii.gz
  done

  # BOLD delay and BOLD correction (see step 2)
  3dTcat -overwrite -prefix $out/BOLD.nii.gz $out/bold_up.nii.gz'[0]' $out/bold_up.nii.gz'[0..398]'
  LN_BOCO -Nulled $out/cbv_up.nii.gz -BOLD $out/BOLD.nii.gz -output $out/tmp.nii.gz
  mv $out/tmp_VASO_LN.nii.gz $out/VASO.nii.gz

  for contrast in BOLD VASO; do
    if [ $contrast = VASO ]; then sign=-1; else sign=1; fi

    # average the 12 trials. The first stimulus starts at volume 16
    trials=""
    for trial in 0 1 2 3 4 5 6 7 8 9 10 11; do
      onset=$((16 + 32 * trial))
      trials="$trials $out/$contrast.nii.gz[$onset..$((onset + 31))]"
    done
    3dMean -overwrite -prefix $out/trial.nii.gz $trials

    # upsampling, mean signal of each layer, then percent signal change relative to the baseline.
    # Averaging first is robust: single voxels at the surface have a baseline close to zero.
    3dresample -overwrite -master $out/layers_box.nii.gz -rmode Cu \
               -prefix $out/scaled.nii.gz -input $out/trial.nii.gz
    3dROIstats -quiet -mask $out/layers_box.nii.gz $out/scaled.nii.gz |
      awk -v run=R$run -v contrast=$contrast -v sign=$sign -v baseline="$baseline" '
        BEGIN { split(baseline, b) }
        { for (layer = 1; layer <= 10; layer++) {
            signal[NR - 1, layer] = $layer
            if (NR - 1 >= b[1] && NR - 1 <= b[2]) base[layer] += $layer / (b[2] - b[1] + 1) } }
        END { for (volume = 0; volume < NR; volume++) for (layer = 1; layer <= 10; layer++)
            print run, contrast, volume, layer, sign * 100 * (signal[volume, layer] / base[layer] - 1) }
      ' >> statistics/time_course.tbl
  done
done
rm -r $out

printf "early $early\nlate $late\npost $post\n" > statistics/time_windows.txt

# average the volumes of each time point
awk -v early="$early" -v late="$late" -v post="$post" '
  BEGIN { split(early, e); split(late, l); split(post, p); print "run contrast timepoint layer Value" }
  NR > 1 {
    t = ""
    if ($3 >= e[1] && $3 <= e[2]) t = "early"
    if ($3 >= l[1] && $3 <= l[2]) t = "late"
    if ($3 >= p[1] && $3 <= p[2]) t = "post"
    if (t != "") { key = $1 " " $2 " " t " " $4; sum[key] += $5; n[key]++; if (n[key] == 1) order[++k] = key }
  }
  END { for (i = 1; i <= k; i++) print order[i], sum[order[i]] / n[order[i]] }
' statistics/time_course.tbl > statistics/time_points.tbl
