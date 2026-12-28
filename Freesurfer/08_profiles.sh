#!/bin/bash
# STEP 8: depth profiles in the ROI (FreeSurfer, FSL)
#
# Input:  rois/rh.rim_sulcus.label    the ROI: 554 vertices in V1, right hemisphere.
#                                     The same piece of cortex as in the LayNii pipeline.
#                                     It belongs to recon/ and does not fit a new recon-all.
#         output/surf/rh.{BOLD,VASO}_{psc,zstat}.mid{000..010}.mgz
# Output: profiles/rim_sulcus_{BOLD,VASO}_{psc,zstat}.txt
#         columns: depth (1 = white, 11 = pial), mean, standard deviation, number of vertices
#         profiles/rim_sulcus_{psc,zstat}.png
#
# A vertex has the same number on all 11 surfaces. The label therefore selects
# the same cortical columns at each depth.

source "$(dirname "$0")/setup.sh"
cd $SUBJECTS_DIR
mkdir -p profiles

for map in BOLD_psc BOLD_zstat VASO_psc VASO_zstat; do
  profile=profiles/rim_sulcus_$map.txt
  rm -f $profile
  for depth in 0 1 2 3 4 5 6 7 8 9 10; do
    surface=mid$(printf "%03d" $depth)
    mri_segstats --slabel $SUBJECT rh $SUBJECTS_DIR/rois/rh.rim_sulcus.label --id 1 \
                 --i output/surf/rh.$map.$surface.mgz --sum output/tmp_stats.txt
    grep -v "#" output/tmp_stats.txt | awk -v d=$((depth + 1)) '{print d, $6, $7, $3}' >> $profile
  done
done

# plots: BOLD and VASO in one graph (column 2 = mean)
for stat in psc zstat; do
  if [ $stat = psc ]; then label="signal change (%)"; else label="z-value"; fi
  awk '{print $2}' profiles/rim_sulcus_BOLD_$stat.txt > output/tmp_BOLD.txt
  awk '{print $2}' profiles/rim_sulcus_VASO_$stat.txt > output/tmp_VASO.txt
  fsl_tsplot -i output/tmp_BOLD.txt,output/tmp_VASO.txt -a BOLD,VASO -t "V1 sulcus"     \
             -x "depth (1 = white matter surface, 11 = pial surface)" -y "$label"      \
             -w 700 -h 400 -o profiles/rim_sulcus_$stat.png
done
rm output/tmp_*
