#!/bin/bash
# STEP 10: compare the depth profiles of the time points (FSL)
#
# As in most layer-fMRI studies, the question is not how large the response is,
# but whether the DIFFERENCE between two conditions depends on the depth.
#
# Input:  statistics/time_course.tbl, statistics/time_points.tbl
# Output: profiles/rim_sulcus_time_points.png       response curves, depth profiles, differences,
#                                                   normalized profiles (mean of the 6 runs)
#         statistics/time_points_differences.txt    mean, standard error, t and p of the 6 runs
#             early-late, post          one line for each depth
#             early-late_normalized     the same for normalized profiles
#             depth = slope             does the difference depend on the depth? A line is fitted to the
#                                       difference of each run, and its slope is tested against zero
#
# Normalized: each profile is divided by the area under its curve (the sum of the 11 depths), run by run.
# This removes the overall response strength. What is left is the shape of the profile.
#
# The 6 runs are from one participant. The errors show how reproducible the result is
# in this participant. They do not allow conclusions about other people.

source "$(dirname "$0")/setup.sh"
cd $SUBJECTS_DIR
mkdir -p profiles output/tmp_plot
tmp=output/tmp_plot

# statistics, and the text files for the plots
awk -v tmp=$tmp '
  function p_value(t,    a) {      # two-sided, 5 degrees of freedom (6 runs)
    a = atan2(t < 0 ? -t : t, sqrt(5))
    return 1 - 2 / 3.14159265 * (a + sin(a) * cos(a) * (1 + 2 / 3 * cos(a) ^ 2))
  }
  function test(contrast, name, label, x,    run, mean, var, sem) {
    mean = var = 0
    for (run = 1; run <= 6; run++) mean += x[run] / 6
    for (run = 1; run <= 6; run++) var += (x[run] - mean) ^ 2 / 5
    sem = sqrt(var / 6)
    printf "%s\t%s\t%s\t%.3f\t%.3f\t%.2f\t%.2g\n", contrast, name, label, mean, sem, mean / sem, p_value(mean / sem)
    return mean
  }
  NR > 1 { run = substr($1, 2); value[$2, $3, run, $4] = $5; area[$2, $3, run] += $5 }
  END {
    print "contrast\tcomparison\tdepth\tmean\tsem\tt\tp"
    split("BOLD VASO", contrasts); split("early-late early-late_normalized post", names)
    for (c = 1; c <= 2; c++) { contrast = contrasts[c]
      for (n = 1; n <= 3; n++) { name = names[n]
        for (run = 1; run <= 6; run++) slope[run] = 0
        for (depth = 1; depth <= 11; depth++) {
          for (run = 1; run <= 6; run++) {
            e = value[contrast, "early", run, depth]; l = value[contrast, "late", run, depth]
            if (name == "early-late_normalized") { e *= 100 / area[contrast, "early", run]; l *= 100 / area[contrast, "late", run] }
            x[run] = (name == "post") ? value[contrast, "post", run, depth] : e - l
            slope[run] += (depth - 6) * x[run] / 110        # least squares, depths 1 to 11
            early[n, depth] += e / 6; late[n, depth] += l / 6
          }
          mean = test(contrast, name, depth, x)
          if (name == "early-late") print mean, 0 > (tmp "/" contrast "_difference.txt")     # with a zero line
          if (name == "post")       print early[1, depth], late[1, depth], mean > (tmp "/" contrast "_profiles.txt")
          if (name == "early-late_normalized") print early[n, depth], late[n, depth] > (tmp "/" contrast "_normalized.txt")
        }
        test(contrast, name, "slope", slope)
      }
      for (i in early) delete early[i]
      for (i in late) delete late[i]
    }
  }' statistics/time_points.tbl > statistics/time_points_differences.txt

# response curves of three groups of depths
awk -v tmp=$tmp '
  NR > 1 && $4 <= 3            { deep[$2, $3]   += $5 / 18 }
  NR > 1 && $4 >= 5 && $4 <= 7 { middle[$2, $3] += $5 / 18 }
  NR > 1 && $4 >= 9            { upper[$2, $3]  += $5 / 18 }
  END {
    split("BOLD VASO", contrasts)
    for (c = 1; c <= 2; c++) for (v = 0; v < 16; v++) { k = contrasts[c]
      print deep[k, v], middle[k, v], upper[k, v] > (tmp "/" k "_response.txt") }
  }' statistics/time_course.tbl

depth_axis="depth (1 = white matter surface, 11 = pial surface)"
size="-w 520 -h 380"
for contrast in BOLD VASO; do
  p=$tmp/$contrast
  fsl_tsplot -i ${p}_response.txt   -a deep,middle,upper -t "$contrast response" -u 3.688 --precision=0 \
             -x "time after stimulus onset (s), stimulus: 0 - 29.5 s" -y "signal change (%)" $size -o ${p}_1.png
  fsl_tsplot -i ${p}_profiles.txt   -a early,late,post -t "$contrast depth profiles" \
             -x "$depth_axis" -y "signal change (%)" $size -o ${p}_2.png
  fsl_tsplot -i ${p}_difference.txt -a "early - late,zero" -t "$contrast difference" \
             -x "$depth_axis" -y "difference (%)" $size -o ${p}_3.png
  fsl_tsplot -i ${p}_normalized.txt -a early,late -t "$contrast normalized by the area" \
             -x "$depth_axis" -y "share of the area (%)" --ymin=0 --ymax=15 $size -o ${p}_4.png
done
pngappend $tmp/BOLD_1.png + $tmp/BOLD_2.png + $tmp/BOLD_3.png + $tmp/BOLD_4.png \
        - $tmp/VASO_1.png + $tmp/VASO_2.png + $tmp/VASO_3.png + $tmp/VASO_4.png profiles/rim_sulcus_time_points.png
rm -r $tmp
