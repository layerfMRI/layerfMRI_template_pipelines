#!/bin/bash
# STEP 1: white matter and pial surfaces from the MPRAGE (FreeSurfer)
#
# ALREADY DONE: the result is in recon/. Run this only to redo it (takes hours).
#
# Input:  data/defaced_S15_MPRAGE_UP_0p75_e1_SPM_0p001_20.nii.gz
#         (0.75 mm MPRAGE, bias-corrected in SPM: regularisation 0.001, FWHM 20 mm)
# Output: recon_new/   (a new folder, so that recon/ is not overwritten;
#                       set SUBJECT=recon_new in setup.sh to use it)

source "$(dirname "$0")/setup.sh"
cd $SUBJECTS_DIR

# -hires keeps the 0.75 mm resolution, the expert file sets "mris_inflate -n 100"
recon-all -subject recon_new -all -hires                                   \
          -i $SUBJECTS_DIR/data/defaced_S15_MPRAGE_UP_0p75_e1_SPM_0p001_20.nii.gz \
          -expert $SUBJECTS_DIR/other/expert_075.txt \
          -parallel -openmp 6
