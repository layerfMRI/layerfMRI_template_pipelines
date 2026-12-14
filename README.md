# Peeling the cortex three ways

**An open template for harmonized layer-fMRI analysis across software platforms**

Code, scan protocols and documentation for the layer-fMRI template dataset (7T VASO + BOLD, session 2025-02-19), analysed by experts of three widely used layer-fMRI software platforms.

## Resources

- **Code, scan protocols and documentation:** this repository
- **Data** (Harvard Dataverse, CC0): [doi.org/10.7910/DVN/UPJZZS](https://doi.org/10.7910/DVN/UPJZZS)
- **Lecture:** [layer-fMRI overview by Jon Polimeni](https://www.youtube.com/watch?v=d-WQmsbF1mo)
- **Analysis videos:** [LayNii/AFNI](https://www.youtube.com/watch?v=kHWwG-Fol2U) (Renzo Huber), [BrainVoyager](https://www.youtube.com/watch?v=jUY2ReXz3PQ) (Rainer Goebel), [FreeSurfer](https://www.youtube.com/watch?v=ACMCMQadYaM) (Anna Blazejewska and Jonathan Polimeni)
- **All lectures and videos:** [YouTube playlist](https://youtube.com/playlist?list=PLuA0pYRPZ4uCCNYSkD8D6pv5hoW7CMMVj)
- **Project page:** [layerfmri.com](https://layerfmri.com)

## Why this project

Layer-fMRI is growing quickly, and the quality of published analyses varies widely. Some of the variation comes from real methodological choices, but a lot of it comes from the fact that every analysis package expects different data and is taught with different examples. It has been hard to tell whether two studies disagree because of the brain or because of the pipeline.

To make this comparable, we collected a **template dataset** that every major layer-fMRI analysis approach can run on, and asked experts of the main software packages to analyse it. Each of them showed, step by step, how to get from the raw scanner data to cortical depth profiles with their own tools. They recorded click-along tutorials and shared their scripts and intermediate results. Everything is open.

![One template dataset, three expert pipelines](ohbm_abstract/figures/pipeline_figure_1000px.png)

## The data

- **Functional:** SS-SI VASO and BOLD, 3D-EPI at 0.8 mm isotropic, 7T. Six runs of a flickering-checkerboard block design (29.5 s on, 29.5 s off) in visual cortex.
- **Anatomical references:** MP2RAGE (0.75 mm), MPRAGE at 0.75 and 0.8 mm with and without pTx, and a distortion-matched T1-weighted EPI ("T1234") with AP and PA phase encoding.
- **Extras for advanced processing:** reverse phase-encoding data, magnitude and phase images, and noise volumes for NORDIC denoising.
- **Intermediate and final results** from every pipeline: motion-corrected runs, activation maps, segmentations, layer files, profiles and statistics.
- **Other datasets for comparison:** 0.3 mm BOLD, 2D multiband, Philips and whole-brain VASO data.

The imaging data are **not** in this repository. Download them (CC0) from [Harvard Dataverse](https://doi.org/10.7910/DVN/UPJZZS). The folder names here match the dataset folders, so scripts can be copied next to the data. The BrainVoyager files work with the free BrainVoyager EDU version.

## The pipelines and the experts

| Pipeline | Expert | Video | Folders here |
|---|---|---|---|
| LayNii + AFNI | Renzo Huber | [watch](https://www.youtube.com/watch?v=kHWwG-Fol2U) | `data_from_scanner/`, `VASOplus_BOLD_across_runs/`, `T1234/`, `Alignment/`, `Layerification/`, `Layer_statistics/`, `structural_reference/` |
| BrainVoyager | Rainer Goebel | [watch](https://www.youtube.com/watch?v=jUY2ReXz3PQ) | `Brain_Voyager/` (protocol and design files; the analysis itself is done in the BrainVoyager GUI) |
| FreeSurfer + FSL | Anna Blazejewska, Jonathan Polimeni | [watch](https://www.youtube.com/watch?v=ACMCMQadYaM) | `Freesurfer/scripts/` |

**LayNii and AFNI:** motion correction with a slab-border mask, BOLD correction of VASO, GLM and model-free trial averages, manual rim drawing in the native EPI space, equivolume layering in LayNii, and layer statistics with AFNI's profile tracking analysis.

**BrainVoyager:** deep-learning tissue segmentation of the MP2RAGE, across-run motion correction, distortion correction, boundary-based registration, and equivolume layering with depth grid lines in a 0.3 mm space.

**FreeSurfer:** high-resolution surface reconstruction, a family of intermediate surfaces between white matter and pial surface, boundary-based registration, projection of statistics onto each cortical depth without resampling the functional data, and intracortical smoothing.

## What we learned

The three pipelines differ in almost every step: how they handle motion, which anatomical reference they use, whether they work in volume or surface space, and how they define cortical depth. Still, with careful processing they arrive at the same depth profiles: BOLD responses that increase toward the cortical surface, flatter VASO profiles without that superficial bias, and a post-stimulus undershoot dominated by superficial layers. You can reach the right answer with any of these tools if you know what each step does and check the results along the way.

![Example images and BOLD depth profiles from the three pipelines](ohbm_abstract/figures/figure2_1000px.png)

*(A) Example images from each pipeline: anatomical reference, exemplary layerification and BOLD activation in the occipital lobe. (B) Cross-pipeline results: BOLD (solid) and inverse VASO (dashed) depth profiles from each pipeline's own plot, each scaled by one factor to a common axis (BOLD peak 13, VASO peak 6.5; units differ: t-values in LayNii and BrainVoyager, z in FreeSurfer; BrainVoyager plots VASO inverted). Error bars show systematic error across runs: 15 % for BOLD, 30 % for VASO. See `ohbm_abstract/figures/`.*

Practical lessons that came up in all three pipelines:

- Look at your data before analysing it. In this dataset, the first two runs have more motion than the rest, and the experts handled this differently.
- Always check the segmentation and the registration. Manual corrections are legitimate when they are documented and shared.
- Show the raw single-condition profiles, not only derived or corrected ones.
- At 0.8 mm, the choice between equivolume and equidistant layering matters much less than resolution, registration and segmentation quality.

## How to use it

Download the data, pick the software you use or want to learn, and follow the video with the scripts open. The numbered scripts in each folder run in order, and the intermediate files let you start at any step. If you are developing a new method, this dataset gives you a reference with known expected results from three independent pipelines. Developers of other layer-fMRI tools are welcome to contribute pipelines for the same data.

## Repository contents

- `DATASET_README.md`: full documentation of the dataset, acquisition and every processing step. Start here.
- `KNOWN_ISSUES.md`: known errors in the scripts, with fixes (e.g. the GLM onset typo).
- `DATAVERSE_DESCRIPTION.md`: suggested text for the Dataverse record.
- `scan_parameter_protocols/`: Siemens protocol exports (`.exar1`, with `.exar1-journal`) and PDF printouts for the functional session (`20250219_SRA`) and the structural session (`STRUCTURAL_REFERENCE_SCANS`). The `.exar1` files can be imported on a Siemens scanner (XA software).
- `other_datasets_worth_browsing/`: protocol printouts for two of the additional datasets (0.3 mm BOLD, whole-brain VASO). The papers in the Dataverse version of this folder are not included here; they are third-party publications.
- `show_room/`: example images of the expected results.
- `Freesurfer/scripts/`: FreeSurfer pipeline (not yet in the Dataverse release). See its README.
- `archive/`: earlier versions of the LayNii/AFNI scripts, superseded by `VASOplus_BOLD_across_runs/`. They still contain the GLM onset typo.
- `ohbm_abstract/`: OHBM abstract draft and the scripts that make the pipeline and profile figures. `ohbm_abstract_body.txt` is an early draft.
- `website/`: the project description for layerfmri.com (WordPress HTML).

`VASOplus_BOLD_across_runs/NIFTI_NORDIC.m` is the NORDIC denoising code by Steen Moeller (CMRR), included as shared in the dataset release. See https://github.com/SteenMoeller/NORDIC_Raw for the current version and its license.

## Acknowledgements

This project started with the third layer-fMRI hands-on course at CMRR in Minneapolis (October 2025), organised by Jonathan Polimeni, Luca Vizioli and Renzo Huber. Thanks to all the experts who shared their time and pipelines, and to Omer Faruk Gulban, Lasse Knudsen, Alessandra Pizzuti, Intan Low, Paul Taylor and Gang Chen for their help.

## License

Scripts and documentation are shared openly along with the CC0 dataset. Please cite the dataset DOI and the software papers listed in `DATASET_README.md`.
