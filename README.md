# Layer-fMRI template dataset: pipelines, protocols and documentation

Code and documentation for the layer-fMRI template dataset (7T VASO + BOLD, session 2025-02-19), analysed with three pipelines:

| Pipeline | Expert | Folders here |
|---|---|---|
| LayNii + AFNI | Renzo Huber | `data_from_scanner/`, `VASOplus_BOLD_across_runs/`, `T1234/`, `Alignment/`, `Layerification/`, `Layer_statistics/`, `structural_reference/` |
| BrainVoyager | Rainer Goebel | `Brain_Voyager/` (protocol and design files; the analysis itself is done in the BrainVoyager GUI) |
| FreeSurfer + FSL | Anna Blazejewska, Jonathan Polimeni | `Freesurfer/scripts/` |

The imaging data are **not** in this repository. Download them (CC0) from Harvard Dataverse: https://doi.org/10.7910/DVN/UPJZZS. The folder names here match the dataset folders, so scripts can be copied next to the data.

Video tutorials: https://youtube.com/playlist?list=PLuA0pYRPZ4uCCNYSkD8D6pv5hoW7CMMVj

## Contents

- `DATASET_README.md`: full documentation of the dataset, acquisition and every processing step. Start here.
- `KNOWN_ISSUES.md`: known errors in the scripts, with fixes (e.g. the GLM onset typo).
- `DATAVERSE_DESCRIPTION.md`: suggested text for the Dataverse record.
- `scan_parameter_protocols/`: Siemens protocol exports (`.exar1`, with `.exar1-journal`) and PDF printouts for the functional session (`20250219_SRA`) and the structural session (`STRUCTURAL_REFERENCE_SCANS`). The `.exar1` files can be imported on a Siemens scanner (XA software).
- `other_datasets_worth_browsing/`: protocol printouts for two of the additional datasets (0.3 mm BOLD, whole-brain VASO). The papers in the Dataverse version of this folder are not included here; they are third-party publications.
- `show_room/`: example images of the expected results.
- `Freesurfer/scripts/`: FreeSurfer pipeline (not yet in the Dataverse release). See its README.
- `archive/`: earlier versions of the LayNii/AFNI scripts, superseded by `VASOplus_BOLD_across_runs/`. They still contain the GLM onset typo.
- `ohbm_abstract/`: OHBM abstract draft and the scripts that make Figure 1 (pipeline overview) and Figure 2 (depth profiles). `ohbm_abstract_body.txt` is an early draft; the current text is in the Google Doc.
- `website/`: project description for layerfmri.com (WordPress HTML).

`VASOplus_BOLD_across_runs/NIFTI_NORDIC.m` is the NORDIC denoising code by Steen Moeller (CMRR), included as shared in the dataset release. See https://github.com/SteenMoeller/NORDIC_Raw for the current version and its license.

## License

Scripts and documentation: shared openly along with the CC0 dataset; please cite the dataset DOI and the software papers listed in `DATASET_README.md`.
