#!/bin/bash
# STEP 2: surfaces at 11 cortical depths (FreeSurfer)
#
# Input:  recon/surf/{lh,rh}.white and thickness
# Output: recon/surf/{lh,rh}.mid000 ... mid010
#         mid000 = white matter surface, mid010 = pial surface, 10% steps between them
#
# A vertex has the same number on all surfaces, so one vertex = one cortical column.

source "$(dirname "$0")/setup.sh"
cd $SUBJECTS_DIR/$SUBJECT/surf

for hemi in lh rh; do
  mris_expand -a 1 -s 0.05 -n 10 -thickness $hemi.white 1 $hemi.mid
done
