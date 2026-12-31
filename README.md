# Rosetta Stone of layer-fMRI analyses

**Dataset resource with three open processing pipelines**

Code, scan protocols and documentation for the layer-fMRI template dataset (7T VASO + BOLD, session 2025-02-19), analysed independently by experts of three widely used layer-fMRI software platforms.

Contributors: Renzo Huber, Alessandra Pizzuti, Anna I. Blazejewska, Omer Faruk Gulban, Lasse Knudsen, Luca Vizioli, Intan Low, Antonia Massmann, Tomoki Arichi, Jonathan R. Polimeni, Rainer Goebel

## Resources

- **Code, scan protocols and documentation:** this repository
- **Data (CC BY 4.0):** [Zenodo](https://doi.org/10.5281/zenodo.17298901), [Harvard Dataverse](https://doi.org/10.7910/DVN/UPJZZS), [Dropbox](https://www.dropbox.com/scl/fo/xx72q9om8tx2lg785j9ux/ADBT4UmsvyEd2_UKCJhCeag?rlkey=n7i91qrasicp4m6npub22xt3y&dl=0), [Google Drive](https://drive.google.com/drive/folders/18joR_Kvil9OK13lZNMmbfOj_WYnETxqU?usp=sharing)
- **Click-along videos:** [LayNii/AFNI](https://www.youtube.com/watch?v=kHWwG-Fol2U) (Renzo Huber), [BrainVoyager](https://www.youtube.com/watch?v=jUY2ReXz3PQ) (Rainer Goebel); all lectures and videos are in the [YouTube playlist](https://youtube.com/playlist?list=PLuA0pYRPZ4uCCNYSkD8D6pv5hoW7CMMVj)
- **Background lectures:** [layer-fMRI overview](https://www.youtube.com/watch?v=d-WQmsbF1mo) (Jonathan Polimeni), [FreeSurfer for laminar fMRI](https://www.youtube.com/watch?v=ACMCMQadYaM) (Anna Blazejewska and Jonathan Polimeni)
- **Free BrainVoyager EDU version** that works with this dataset: [brainvoyager.com/downloads](https://brainvoyager.com/downloads/brainvoyager/)
- **Project page:** [layerfmri.com/rosettastone](https://layerfmri.com/rosettastone/)

## Why this project

Layer-fMRI studies are growing rapidly. However, the methods are complex, study quality varies widely, and analyses are hard to compare, because every software package requires different inputs (whole-brain T1-weighted images, distortion-matched anatomy, ...) and makes different assumptions. Even experts may not appreciate all the differences. This has led to distracting discussions about analysis details, and about whether differences between studies reflect true neurophysiological effects or merely analysis choices.

So we asked experts to analyse the same representative layer-fMRI dataset with three independent pipelines: LayNii/AFNI, BrainVoyager and FreeSurfer. This serves as a **“Rosetta Stone” of layer-fMRI analysis**: the same data translated into three analysis languages, showing that different procedures yield the same result. And it is free training material for newcomers. All data, scripts, intermediate results and click-along video tutorials are openly available.

![One template dataset, three expert pipelines](website/figures/pipeline_figure_1000px.png)

*One template dataset, three parallel analysis pipelines. Rows show the processing stages and the choice each pipeline made; all three converge on cortical depth profiles.*

## The data

- **Functional:** SS-SI VASO and BOLD, 3D-EPI at 0.8 mm isotropic, 7T (24 slices, TE/TI/TRvol = 20/1193/1365 ms, GRAPPA 4). Six runs of a flickering-checkerboard block design (12 blocks of 29.5 s on/off) in primary visual cortex.
- **Anatomical references for every pipeline:** MP2RAGE (0.75 mm), MPRAGE with and without pTx, a distortion-matched T1-weighted EPI ([T1234, Kan et al., 2025](https://doi.org/10.1002/mrm.30480)) and reverse phase-encoding scans.
- **Extras for advanced processing:** magnitude and phase images, and noise volumes for NORDIC denoising.
- **Intermediate and final results** from every pipeline: motion-corrected runs, activation maps, segmentations, layer files, profiles and statistics.
- **Other datasets worth browsing:** 0.3 mm BOLD, 2D multiband, Philips and whole-brain VASO data.

The imaging data are **not** in this repository. Download them (CC BY 4.0) from [Zenodo](https://doi.org/10.5281/zenodo.17298901), [Harvard Dataverse](https://doi.org/10.7910/DVN/UPJZZS), [Dropbox](https://www.dropbox.com/scl/fo/xx72q9om8tx2lg785j9ux/ADBT4UmsvyEd2_UKCJhCeag?rlkey=n7i91qrasicp4m6npub22xt3y&dl=0) or [Google Drive](https://drive.google.com/drive/folders/18joR_Kvil9OK13lZNMmbfOj_WYnETxqU?usp=sharing). There is one zip file per pipeline (`LayNii.zip`, `FreeSurfer.zip`, `BrainVoyager.zip`) with the data, the scripts and the manual. The BrainVoyager files work with the free BrainVoyager EDU version.

## Three pipelines, three experts

| Pipeline | Expert | Video | Folders here |
|---|---|---|---|
| LayNii + AFNI | Renzo Huber | [watch](https://www.youtube.com/watch?v=kHWwG-Fol2U) | [`LayNii/`](LayNii/README.md) ([step-by-step manual](https://layerfmri.github.io/layerfMRI_template_pipelines/LayNii/LayNii_manual.html)) |
| BrainVoyager | Rainer Goebel | [watch](https://www.youtube.com/watch?v=jUY2ReXz3PQ) | [`Brain_Voyager/`](Brain_Voyager/README.md) ([step-by-step manual with screenshots](https://layerfmri.github.io/layerfMRI_template_pipelines/Brain_Voyager/BrainVoyager_manual.html); the analysis is done in the BrainVoyager GUI) |
| FreeSurfer + FSL | Anna Blazejewska, Jonathan Polimeni | [background lecture](https://www.youtube.com/watch?v=ACMCMQadYaM) | [`Freesurfer/`](Freesurfer/README.md) ([step-by-step manual](https://layerfmri.github.io/layerfMRI_template_pipelines/Freesurfer/FreeSurfer_manual.html)) |

**LayNii and AFNI** (Renzo Huber): slab-masked rigid motion correction, BOLD correction of VASO, GLM and model-free trial averages, manual rim definition in upsampled native EPI space (0.2 mm), equivolume layering, and layer profile statistics.

**BrainVoyager** (Rainer Goebel): deep-learning segmentation of the MP2RAGE, novel slab-optimized motion correction, top-up-like distortion correction, boundary-based registration, and equivolume layering with depth grid lines.

**FreeSurfer and FSL** (Anna Blazejewska and Jonathan Polimeni): high-resolution surface reconstruction, FSL GLM, boundary-based registration, projection of statistics onto each cortical depth without resampling the functional data, and intracortical smoothing.

## Same data, same answer

All pipelines detected robust BOLD and VASO responses in stimulated V1, with negative responses in the surround. The pipelines made different choices at nearly every step: run selection (one pipeline excluded the high-motion runs 1-2), anatomical reference, volume- versus surface-based depth definition, and layering scheme. Still, the three approaches produced consistent depth profiles: BOLD responses increased toward the pial surface, VASO profiles lacked this superficial bias, and the BOLD post-stimulus undershoot was dominated by superficial depths.

Because all intermediate results are shared, we could trace where the pipelines diverge: mainly in motion handling and registration, not in equivolume versus equidistant layering, which mattered little at 0.8 mm.

![Example images and depth profiles from the three pipelines](ohbm_abstract/figures/figure2_1000px.png)

*(A) Example images from each pipeline (columns): anatomical reference, exemplary layerification and BOLD activation in the occipital lobe. (B) Cross-pipeline results: BOLD (solid) and inverse VASO (dashed) depth profiles on a common axis (a.u.); error bars show systematic error across runs. Each profile is scaled by one factor to a common axis (BOLD peak 13, VASO peak 6.5; units differ: t-values in LayNii and BrainVoyager, z in FreeSurfer; BrainVoyager plots VASO inverted). Error bars: 15 % for BOLD, 30 % for VASO. See `ohbm_abstract/figures/`.*

Practical lessons that came up in all three pipelines:

- Look at your data before analysing it. In this dataset, the first two runs have more motion than the rest, and the experts handled this differently.
- Always check the segmentation and the registration. Manual corrections are legitimate when they are documented and shared.
- Show the raw single-condition profiles, not only derived or corrected ones.
- At 0.8 mm, the choice between equivolume and equidistant layering matters much less than resolution, registration and segmentation quality.

## What this resource is good for

- **Educational resource:** training material for newcomers, in their lab's favourite software tool.
- **There are many good layer-fMRI analysis pipelines:** this comparison shows that there is no such thing as a single “best practice”. All pipelines provided the same laminar result. This may help in rebuttals to reviewer #2, who wants things done their way.
- **Discussion platform for the real needs in layer-fMRI:** agreement across three independent pipelines lets experts discuss good quality-control principles and develop artifact-hunting skills.
- **Towards a layer-fMRIPrep:** the same dataset analysed by 7 expert labs allows the field, for the first time, to identify and address the main challenges towards a potential fMRIPrep-like pipeline for layer-fMRI.

## Disk space

Free space that each pipeline needs on your computer, measured with this dataset. You only need the pipeline that you want to use.

| Pipeline | Input data | Results | Recommended free space | Software (in addition) |
|---|---|---|---|---|
| LayNii + AFNI | 4 GB | 10 GB | **20 GB** | 3 GB (AFNI, R, LayNii) |
| FreeSurfer + FSL | 4 GB | 35 GB | **50 GB** | 22 GB (FreeSurfer 14 GB, FSL 8 GB) |
| BrainVoyager EDU, BOLD only | 4 GB | 20 GB | **30 GB** | 2 GB, including the installer |
| BrainVoyager EDU, BOLD and VASO | 4 GB | 40 GB | **50 GB** | 2 GB, including the installer |

If you download zip files, you need the space of the zip file as well until you delete it. The results can be deleted; the pipelines create them again.

## How to use it

Download the data, pick the software you use or want to learn, open the manual of the pipeline and follow the steps. The numbered scripts in each folder run in order, and the intermediate files let you start at any step. If you are developing a new method, this dataset gives you a reference with known expected results from three independent pipelines. Developers of other layer-fMRI tools are welcome to contribute pipelines for the same data.

## Repository contents

- `DATASET_README.md`: documentation of the acquisition and of the October 2025 release, with its folders and processing steps.
- `KNOWN_ISSUES.md`: known errors in the 2025 scripts and the shared data, and how they were fixed.
- `DATAVERSE_DESCRIPTION.md`: suggested text for the Dataverse record.
- `scan_parameter_protocols/`: Siemens protocol exports (`.exar1`, with `.exar1-journal`) and PDF printouts for the functional session (`20250219_SRA`) and the structural session (`STRUCTURAL_REFERENCE_SCANS`). The `.exar1` files can be imported on a Siemens scanner (XA software).
- `other_datasets_worth_browsing/`: protocol printouts for two of the additional datasets (0.3 mm BOLD, whole-brain VASO). The images are in `other_datasets_worth_browsing.zip` of the dataset.
- `show_room/`: example images of the expected results, and figures that compare the pipelines (`compare_pipelines.py`, `make_comparison_figures.py`). The [layer profiles of all three pipelines](show_room/comparison_layer_profiles_three_pipelines.png) are in one figure, and so are the [early and late profiles](show_room/comparison_time_points_three_pipelines.png) (`compare_time_points.py`). These scripts need Python and the results of the pipelines; the pipelines themselves do not need Python.
- `LayNii/`, `Freesurfer/`: the revised pipelines (December 2026), each with a manual and a README. Both process VASO and BOLD from the raw runs to layer profiles in the same ROI, a sulcus in V1. Each pipeline runs on its own: the ROI comes ready to use for both.
- `data_from_scanner/`, `structural_reference/`: DICOM conversion and defacing, as done for the shared dataset.
- `T1234/`: processing of the distortion-matched T1-weighted EPI. Not used by any of the three pipelines; it is an extra for future ones.
- `archive/scripts_2025/`: the scripts as used in the October 2025 course and shown in the videos. The Dataverse release contains these versions. They have the errors listed in `KNOWN_ISSUES.md`.
- `archive/` (other folders): even earlier versions of the LayNii/AFNI scripts.
- `ohbm_abstract/`: OHBM abstract draft and the scripts that make the pipeline and profile figures. `ohbm_abstract_body.txt` is an early draft.
- `website/`: the layerfmri.com post for this project (WordPress block HTML) and its figures, published at [layerfmri.com/rosettastone](https://layerfmri.com/rosettastone/).

`LayNii/optional/NIFTI_NORDIC.m` is the NORDIC denoising code by Steen Moeller (CMRR), included as shared in the dataset release. See https://github.com/SteenMoeller/NORDIC_Raw for the current version and its license.

## Acknowledgements

This project started with the third layer-fMRI hands-on course at CMRR in Minneapolis (October 2025), organised by Jonathan Polimeni, Luca Vizioli and Renzo Huber. Thanks to all the experts who shared their time and pipelines, and to Paul Taylor and Gang Chen for their help. Funding: 1R01CA296008-01A1, 2R01EY030434-06, P41EB030006, S10OD032125.

## License

Scripts and documentation are shared openly along with the dataset (CC BY 4.0). Please cite the dataset DOI and the software papers listed in `DATASET_README.md`.
