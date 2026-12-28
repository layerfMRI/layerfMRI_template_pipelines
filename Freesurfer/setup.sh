# Paths. This is the only file that needs to be edited on a new computer.
# Every script loads it with "source".

export FREESURFER_HOME=/Applications/freesurfer/7.4.1
source $FREESURFER_HOME/SetUpFreeSurfer.sh > /dev/null

export FSLDIR=/usr/local/fsl
source $FSLDIR/etc/fslconf/fsl.sh
export PATH=$FSLDIR/bin:$PATH

export PYTHON=~/miniconda3/bin/python3   # any Python with numpy and matplotlib (for the plots)

# the pipeline folder: contains data/, recon/, other/, rois/ and scripts/
export SUBJECTS_DIR=$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)
export SUBJECT=recon
export FSLOUTPUTTYPE=NIFTI_GZ
