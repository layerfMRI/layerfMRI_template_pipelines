# BrainVoyager pipeline

The analysis is done in the graphical interface of BrainVoyager. It works with the free EDU version (24.2 or later).

**Start here: [open the manual](https://layerfmri.github.io/layerfMRI_template_pipelines/Brain_Voyager/BrainVoyager_manual.html)** in your browser. It has 18 steps from the raw data to layer profiles of BOLD (steps 1 to 15) and VASO (steps 16 and 17), and a comparison of early, late and post-stimulus profiles (step 18). Each step has a short version and click-along screenshots that you can open. It follows the [video tutorial](https://www.youtube.com/watch?v=jUY2ReXz3PQ) by Rainer Goebel.

**Data:** `BrainVoyager.zip` from [Zenodo](https://doi.org/10.5281/zenodo.17298901), [Harvard Dataverse](https://doi.org/10.7910/DVN/UPJZZS), [Dropbox](https://www.dropbox.com/scl/fo/xx72q9om8tx2lg785j9ux/ADBT4UmsvyEd2_UKCJhCeag?rlkey=n7i91qrasicp4m6npub22xt3y&dl=0) or [Google Drive](https://drive.google.com/drive/folders/18joR_Kvil9OK13lZNMmbfOj_WYnETxqU?usp=sharing).

| File | Content |
|---|---|
| `BrainVoyager_manual.html` | The manual as one file. Download it to use it offline (GitHub does not display it here). |
| `prepared_files.zip` | The small prepared files that the manual needs, including `eduexdat.bin`. Unpack it in `BrainVoyager/data`. |
| [tissue maps](https://github.com/layerfMRI/layerfMRI_template_pipelines/releases/tag/brainvoyager-files) (539 MB) | The prepared tissue maps for step 2 of the manual |
| `rim_sulcus.voi` | The region of interest of the LayNii and FreeSurfer pipelines, in BrainVoyager format |
| `roi_conversion/` | How `rim_sulcus.voi` was made (not needed for the tutorial) |
| other folders | Protocol and design files |

**Install the free EDU version:** [macOS (Apple silicon)](https://download.brainvoyager.com/temp/layer-fmri-course-cmrr/BrainVoyager_EDU_24.2-b2_arm64_Installer.pkg) or [Windows 11](https://download.brainvoyager.com/bv/setup_bv-edu_v24.2-b1_win-x64.exe).

The data are in the folder `BrainVoyager/data` of the dataset. Import `eduexdat.bin` first (step 1 of the manual). Without it, the EDU version does not open the files.

**Disk space:** 30 GB of free space for BOLD, or 50 GB for BOLD and VASO. This includes 4 GB of input data. The two largest files have 8 GB and 16 GB.

Limits: the VASO part starts from a prepared average of four runs. EDU does not open files written by the distortion correction plugin, so step 10 uses a prepared file.
