#!/bin/bash
# OPTIONAL: BOLD main response and post-stimulus undershoot, without a GLM (AFNI)
#
# Input:  output/mean_bold.nii.gz   (step 2: run average, 200 volumes, TR 3.688 s)
# Output: output/trial_average.nii.gz          16 volumes: 8 rest + 8 stimulation
#         output/BOLD_main_response.nii.gz     percent signal change
#         output/BOLD_undershoot.nii.gz        percent signal change (negative = undershoot)

cd "$(dirname "$0")/../.."

# average the 12 trials
trials=""
for start in 0 16 32 48 64 80 96 112 128 144 160 176; do
  trials="$trials output/mean_bold.nii.gz[$start..$((start + 15))]"
done
3dMean -overwrite -prefix output/trial_average.nii.gz $trials

# baseline: end of the rest period (volumes 6-7)
# main response: end of the stimulation (volumes 13-15)
3dcalc -overwrite -prefix output/BOLD_main_response.nii.gz                             \
       -a output/trial_average.nii.gz'[13]' -b output/trial_average.nii.gz'[14]'       \
       -c output/trial_average.nii.gz'[15]'                                            \
       -d output/trial_average.nii.gz'[6]'  -e output/trial_average.nii.gz'[7]'        \
       -expr '100 * ((a+b+c)/3 - (d+e)/2) / ((d+e)/2)'

# undershoot: 11-18 s after the end of the previous stimulation (volumes 3-4)
3dcalc -overwrite -prefix output/BOLD_undershoot.nii.gz                                \
       -a output/trial_average.nii.gz'[3]' -b output/trial_average.nii.gz'[4]'         \
       -d output/trial_average.nii.gz'[6]' -e output/trial_average.nii.gz'[7]'         \
       -expr '100 * ((a+b)/2 - (d+e)/2) / ((d+e)/2)'
