# Suggested Dataverse metadata (draft for DOI 10.7910/DVN/UPJZZS)

The current record says only "This data set serves as a training dataset of layer-fMRI preporcessing". Suggested replacement fields follow.

**Title:** Layer-fMRI template dataset: VASO and BOLD at 7T with multiple anatomical references, analysed in LayNii/AFNI, BrainVoyager and FreeSurfer

**Description:**

This dataset is a shared test bed for layer-fMRI (laminar, depth-resolved fMRI) analysis. One participant was scanned at 7T with SS-SI VASO and BOLD (3D-EPI, 0.8 mm isotropic, 6 runs of a flickering-checkerboard block design in visual cortex). The dataset includes the reference data different analysis packages need: MP2RAGE and MPRAGE (0.75 and 0.8 mm, with and without pTx), a distortion-matched T1-weighted 3D-EPI ("T1234") with AP and PA phase encoding, reverse phase-encoding functional data, magnitude and phase images, and noise volumes for NORDIC denoising.

Experts analysed the data with three widely used approaches: LayNii and AFNI (Renzo Huber), BrainVoyager (Rainer Goebel), and FreeSurfer (Anna Blazejewska, Jonathan Polimeni). Their scripts, intermediate files and final layer profiles are included, so each step can be reproduced or compared across pipelines. Click-along video tutorials recorded at the 2025 layer-fMRI hands-on course at CMRR, Minneapolis, are at https://youtube.com/playlist?list=PLuA0pYRPZ4uCCNYSkD8D6pv5hoW7CMMVj. The BrainVoyager files can be used with the free BrainVoyager EDU version.

See README.md for the folder structure, acquisition parameters and processing steps, and KNOWN_ISSUES.md for corrections to the scripts.

**Keywords:** layer fMRI; laminar fMRI; cortical depth; VASO; CBV; BOLD; 7 Tesla; high-resolution fMRI; LayNii; AFNI; BrainVoyager; FreeSurfer; NORDIC; tutorial; open data

**Subject:** Medicine, Health and Life Sciences; Computer and Information Science

**Authors / contributors to consider:** Renzo Huber (Martinos Center, MGH; data acquired at NIH), Rainer Goebel, Anna Blazejewska, Jonathan Polimeni, plus others as appropriate.

**Related material:** video playlist (above); https://layerfmri.com
