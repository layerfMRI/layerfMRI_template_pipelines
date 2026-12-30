#!/bin/bash
# STEP 8: do the layer profiles of BOLD and VASO differ? (AFNI PTA)
#
# Input:  statistics/profiles.tbl
# Output: statistics/PTA-stat.txt          effects of layer, layer x condition, run
#         statistics/PTA-prediction.txt    fitted profiles with standard errors
#
# PTA is part of AFNI and runs on R. If it reports missing packages:
#   rPkgsInstall -pkgs 'mgcv,data.table,ggplot2'
# Method: Chen et al., 2021, NeuroImage 233:117891

cd "$(dirname "$0")/../statistics"

# the points at which the fitted profiles are evaluated
echo "run layer Condition pred" > prediction.tbl
for layer in 1 2 3 4 5 6 7 8 9 10; do echo "R1 $layer -1 VASO"; done >> prediction.tbl
for layer in 1 2 3 4 5 6 7 8 9 10; do echo "R1 $layer 1 BOLD";  done >> prediction.tbl

rm -f PTA-stat.txt PTA-prediction.txt     # PTA does not replace existing results
PTA -prefix PTA -input profiles.tbl                                \
    -model 's(layer)+s(layer,by=Condition)+s(run,bs="re")'         \
    -vt run 's(run)' -Y Value                                      \
    -prediction prediction.tbl
