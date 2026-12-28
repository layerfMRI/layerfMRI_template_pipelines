# BrainVoyager pipeline

The analysis is done in the graphical interface of BrainVoyager. It works with the free EDU version (24.2 or later).

**Start here:** download [`BrainVoyager_manual.html`](BrainVoyager_manual.html) and open it in a browser. It has 15 steps from the raw data to a BOLD layer profile. Each step has a short version and click-along screenshots that you can open. It follows the [video tutorial](https://www.youtube.com/watch?v=jUY2ReXz3PQ) by Rainer Goebel.

| File | Content |
|---|---|
| `BrainVoyager_manual.html` | The manual, one file, works offline |
| `rim_sulcus.voi` | The region of interest of the LayNii and FreeSurfer pipelines, in BrainVoyager format |
| `roi_conversion/` | How `rim_sulcus.voi` was made (not needed for the tutorial) |
| other folders | Protocol and design files |

**Install the free EDU version:** [macOS (Apple silicon)](https://download.brainvoyager.com/bv/BrainVoyager_EDU_24.2-b1_arm64_Installer.pkg) or [Windows 11](https://download.brainvoyager.com/bv/setup_bv-edu_v24.2-b1_win-x64.exe).

The data are in the folder `BrainVoyager/data` of the dataset. Import `eduexdat.bin` first (step 1 of the manual). Without it, the EDU version does not open the files.

Limits: the manual covers BOLD, not VASO. EDU does not open files written by the distortion correction plugin, so step 10 uses a prepared file.
