# Layer-fMRI template dataset (template2p0, 20250219_SRA)

A single-subject 7T layer-fMRI dataset collected so that **every major layer-fMRI analysis package can run on the same data**. It contains VASO and BOLD functional runs, a range of anatomical references, and the scripts and intermediate results that software experts produced when they analysed it in LayNii/AFNI, BrainVoyager and FreeSurfer.

- **Data (CC BY 4.0):** [Zenodo](https://doi.org/10.5281/zenodo.17298901), [Harvard Dataverse](https://doi.org/10.7910/DVN/UPJZZS), [Dropbox](https://www.dropbox.com/scl/fo/xx72q9om8tx2lg785j9ux/ADBT4UmsvyEd2_UKCJhCeag?rlkey=n7i91qrasicp4m6npub22xt3y&dl=0), [Google Drive](https://drive.google.com/drive/folders/18joR_Kvil9OK13lZNMmbfOj_WYnETxqU?usp=sharing)
- **Note:** sections 3 to 5 describe the folders and scripts of the October 2025 release. The current release (December 2026) has one zip file per pipeline, each with its own manual.
- **Video tutorials:** [2025 layer fMRI educational workshop playlist](https://youtube.com/playlist?list=PLuA0pYRPZ4uCCNYSkD8D6pv5hoW7CMMVj)
- **Background:** https://layerfmri.com
- **Contact:** Renzo Huber (renzohuber@gmail.com)

---

## 1. Why this dataset exists

Layer-fMRI analyses differ widely in quality, and results produced with different software are hard to compare because every package expects different inputs: some need a whole-brain T1, some a distortion-matched T1, some a non-BOLD contrast. This dataset was acquired to be usable by all of them. It includes:

- functional data in two contrasts (VASO, which is CBV-weighted, and BOLD), interleaved in the same acquisition;
- several anatomical references (MP2RAGE, MPRAGE with and without pTx, and a distortion-matched T1-weighted EPI);
- reverse phase-encoding data for distortion correction;
- magnitude and phase images, plus noise volumes for NORDIC denoising.

Experts in each package analysed the data, recorded click-along tutorials, and shared their scripts and intermediate files. The material was used for the third layer-fMRI hands-on course at CMRR, Minneapolis, on October 13–14, 2025.

| Pipeline | Expert(s) | Folder(s) | Video |
|---|---|---|---|
| LayNii + AFNI | Renzo Huber | `data_from_scanner`, `VASOplus_BOLD_across_runs`, `Layerification`, `Layer_statistics`, `Alignment`, `T1234` | [Layer-fMRI Tutorial with LayNii and AFNI](https://www.youtube.com/watch?v=kHWwG-Fol2U), [Quick layer-fMRI analysis pipeline](https://www.youtube.com/watch?v=2gJ282a4J_o) |
| BrainVoyager | Rainer Goebel | `Brain_Voyager` | [Mesoscopic-Scale fMRI Analysis in BrainVoyager](https://www.youtube.com/watch?v=jUY2ReXz3PQ), [course material walk-through](https://www.youtube.com/watch?v=vpCLxR98RPM) |
| FreeSurfer (+ FSL) | Anna Blazejewska, Jonathan Polimeni | `Freesurfer` (scripts distributed separately, see §5.9) | [Freesurfer processing pipeline for laminar fMRI](https://www.youtube.com/watch?v=ACMCMQadYaM) |
| Overview lecture | Jonathan Polimeni | | [Layer fMRI: An Overview](https://www.youtube.com/watch?v=d-WQmsbF1mo) |

---

## 2. Acquisition

| | |
|---|---|
| Date | 2025-02-19 (session `20250219_SRA`) |
| Scanner | Siemens MAGNETOM 7T (investigational device, syngo MR E12), NIH FMRIF |
| Coil | 8Tx/32Rx head coil (Nova). pTx was used for one structural reference only, not for fMRI. |
| Subjects | 1 (`sub-demo`) |
| Protocol PDFs and .exar1 files | `scan_parameter_protocols/` |

### 2.1 Functional: SS-SI VASO with 3D-EPI

| Parameter | Value |
|---|---|
| Sequence | SS-SI VASO, 3D-EPI (`rslh_ep3d_vaso_nih5kk`) |
| Resolution | 0.796 × 0.796 × 0.8 mm (nominal 0.8 mm iso) |
| Matrix / slices | 226 × 224, 24 slices (thin slab over visual cortex) |
| TE / TI / flip angle | 20 ms / 1193 ms / 45° |
| Acceleration | GRAPPA 4, partial Fourier 6/8 |
| Effective echo spacing | 0.28 ms |
| Volume TR | 3.688 s per nulled+not-nulled pair (1.844 s after temporal upsampling ×2) |
| Volumes per run | 202 per contrast: 200 task volumes followed by 2 noise volumes (no excitation, for NORDIC) |
| Runs | 6 task runs (AP), plus 1 short test run (S3–S6) and 1 PA reference (S19/S20, 10 volumes) |

**Task:** flickering checkerboard covering part of the visual field. 12 blocks of 29.5 s stimulation alternating with 29.5 s rest (8 volume-pairs each, one 16-pair cycle = 59 s). Each run starts and ends with rest. Onsets are `3.688 × (8 + 16·N)` s for N = 0…11. BrainVoyager protocols: `Brain_Voyager/niftis_bold/Flickering-Checkerboard.prt`; FSL 3-column timing: `Freesurfer/other/design.txt`.

**Expected responses:** strong BOLD and VASO activation in V1 within the stimulated part of the visual field, a pronounced post-stimulus undershoot, and negative responses in the unstimulated surround (see `show_room/`).

**Motion note:** runs 1–2 contain clearly more motion than runs 3–6. The BrainVoyager pipeline uses runs 3–6 only; the LayNii pipeline averages all 6 after motion correction; the FreeSurfer example processes run 4 and then averages runs.

### 2.2 Anatomical references

| Series | Description | Resolution | Files |
|---|---|---|---|
| S3–S6 | MP2RAGE (INV1, INV2, T1 map, UNI) | 0.75 mm iso | `structural_reference/defaced_S3…S6_*` |
| S9 | MPRAGE, "UP" (universal pTx pulses) | 0.8 mm iso | `structural_reference/defaced_S9_MPRAGE_UP_0p8_e1.nii` |
| S12 | MPRAGE, "CP" (circularly polarized) | 0.8 mm iso | `structural_reference/defaced_S12_MPRAGE_CP_0p8_e1.nii` |
| S15 | MPRAGE, "UP" | 0.75 mm iso | `structural_reference/defaced_S15_MPRAGE_UP_0p75_e1.nii` (used for FreeSurfer `recon-all`) |
| S21/S23, S29/S31 | "T1234": T1-weighted 3D-EPI, two inversion times, AP and PA phase encoding, 4 volumes each | 0.82 mm iso | `T1234/` |

The T1234 data share the readout of the functional data, so they have matching distortions and can serve as a distortion-matched anatomical reference for layering.

> Series numbers S3–S15 in `structural_reference/` come from a separate structural session (`STRUCTURAL_REFERENCE_SCANS.pdf`). They are not the same S-numbers as the functional session (`20250219_SRA_templ.pdf`).

All structural images are defaced (`structural_reference/remove_face.sh`, FSL `fsl_deface` plus a manual mask for the MP2RAGE).

---

## 3. Software used

| Tool | Version mentioned in scripts or lectures | Used for |
|---|---|---|
| dcm2niix | – | DICOM to NIfTI |
| AFNI | 25.0.07 (`adjunct_deob_around_origin` needs ≥ 25) | motion correction, GLM, resampling, distortion correction (`3dQwarp`) |
| LayNii | 2.2.1 | BOLD correction, QA, layering, profiles |
| MATLAB + NORDIC | R2024a | thermal-noise denoising (optional) |
| SPM | – | bias-field correction |
| ITK-SNAP | – | manual rim drawing, initial registration matrix |
| ANTs | – | functional-to-anatomical registration |
| AFNI PTA (R) | – | layer statistics |
| BrainVoyager | 24.2 (free EDU version works) | full BrainVoyager pipeline |
| FreeSurfer | 7.4 | surface reconstruction, surface-based layering |
| FSL | – | FEAT GLM, detrending in FreeSurfer pipeline |

---

## 4. Folder overview

| Folder | Content | Pipeline |
|---|---|---|
| `data_from_scanner/` | All series converted to NIfTI + JSON (magnitude and phase), conversion script | all |
| `scan_parameter_protocols/` | Siemens protocol printouts (PDF) and exportable protocols (`.exar1`) | all |
| `structural_reference/` | Defaced MP2RAGE and MPRAGE images, denoised and border-enhanced UNI | all |
| `VASOplus_BOLD_across_runs/` | Motion correction, NORDIC, BOLD correction, GLM, QA maps | LayNii/AFNI |
| `Layerification/` | Upsampling, rim, layers, layer profiles | LayNii |
| `Layer_statistics/` | Profile statistics with AFNI PTA | LayNii/AFNI |
| `Alignment/` | Distortion correction (AP/PA) and registration to T1 | AFNI/ANTs |
| `T1234/` | Distortion-matched T1-weighted EPI processing | AFNI/LayNii/SPM |
| `Brain_Voyager/` | BrainVoyager project files and intermediates | BrainVoyager |
| `Freesurfer/` | `recon-all` output, bias-corrected MPRAGE, FEAT design, registration init | FreeSurfer |
| `show_room/` | Example images of the expected results | – |
| `other_datasets_worth_browsing/` | Other sub-millimetre datasets for comparison | – |
| `prep_on_server.sh` | Copy-paste notes used to set up the workshop server (not meant to be run) | – |

Each script is numbered in the order it is meant to run: `00_` conversion and quick look, `01_`–`03_` functional preprocessing and activation, `04_`–`06_` layering, `07_` statistics and distortion correction, `08_` registration.

---

## 5. Folder details

### 5.1 `data_from_scanner/`

- `00_conv.sh`: converts each DICOM series folder with `dcm2niix` and renames outputs to BIDS-like snippets: `_S00` → `_cbv` (nulled/VASO images), `_S01` → `_bold` (not-nulled images), `_M` → `_magnitude1`, `_P_ph` → `_phase1`.
- `00_A_quicklook_at_data.sh`: first look with `LN_INFO`.
- `nii/`: every series of the functional session as NIfTI + JSON sidecar.

File name pattern: `S<series>_<protocol>_<AP|PA>_run<N>_<cbv|bold>_<magnitude1|phase1>.nii.gz`. `cbv` files are the blood-nulled images; they still contain BOLD contamination until the BOLD correction step.

### 5.2 `VASOplus_BOLD_across_runs/` (LayNii/AFNI functional pipeline)

| Step | Script | Main outputs |
|---|---|---|
| 0 (optional) | `00_NORDIC.sh` (+ `NORDIC_wrapper_noise.m`, `NIFTI_NORDIC.m`) | NORDIC-denoised runs, written over the input names. Magnitude-only, using the 2 noise volumes. Work on a copy. |
| 1 | `01_moco_cbvbold.sh` | `moma.nii.gz` (motion mask excluding the outer slab slices), `moco_bold_10X.nii.gz`, `moco_cbv_10X.nii.gz`, `ALLIN_*.aff12.1D`. Rigid-body `3dAllineate` to the mean of volumes 3–5; noise volumes removed; volume 0 replaced by volume 1. |
| 2 | `02_BOCO_cbvbold_across_runs.sh` | Run averages `BOLD.nii.gz`, `Nulled.nii.gz`; temporally upsampled `*_intemp.nii.gz`; BOLD-corrected `VASO_intemp.nii.gz`; QA maps `*_intemp_{mean,tSNR,stdev,skew,kurt,autocorr,…}.nii.gz` from `LN_SKEW`; `structure.nii.gz` (mean VASO, a T1-weighted reference for layering) |
| 3a | `03_activation_GLM.sh` | `STATS_{BOLD,VASO}.nii.gz`, `beta_*`, `tstat_*`, `beta_percent_beta_*` (% signal change), `HRF_*`. VASO is sign-flipped so activation is positive. |
| 3b | `03_activation_TimeEarlyLate.sh` | Model-free trial average; `beta_percent_beta_main_response.nii.gz` and `beta_percent_beta_PSU_response.nii.gz` (post-stimulus undershoot) |

`motion_corrected/` holds the motion-corrected runs, so you can skip step 1. Runs are indexed 100–105 in acquisition order (run 1–6).

**`cond_*` files** are the inputs to the layering step:

| File | Content (as written by the scripts) |
|---|---|
| `cond_1a.nii.gz` | VASO t-statistic (GLM) |
| `cond_2a.nii.gz` | BOLD t-statistic (GLM) |
| `cond_1b.nii.gz` | BOLD % signal change, main response (trial average) |
| `cond_2b.nii.gz` | BOLD % signal change, post-stimulus undershoot (trial average) |

The comments in `Layerification/06_extracting_profiles.sh` describe this mapping differently (see `KNOWN_ISSUES.md`).

### 5.3 `Layerification/` (LayNii)

| Step | Script / file | Notes |
|---|---|---|
| 4 | `04_upsample.sh` | Cubic resampling of `structure` and `cond_*` to 0.2 mm iso → `scaled_*.nii.gz` |
| – | `rim.nii.gz` | Rim drawn manually in ITK-SNAP on `scaled_structure.nii.gz`. Values: 1 = CSF/pial border, 2 = WM border, 3 = GM. Examples in `example_rimfiles/`. |
| 5 | `05_layerification.sh` | `LN2_LAYERS -nr_layers 10 -equivol` → `rim_layers_equivol`, `rim_layers_equidist`, `rim_metric_*`, `rim_midGM_*` |
| 6 | `06_extracting_profiles.sh` | `LN2_PROFILE` → `layer_profile_cond_*.txt` |

Profile text files have 4 columns: layer (1 = WM side, 10 = CSF side), mean, spatial standard deviation, number of voxels.

### 5.4 `Layer_statistics/`

`07_statistics.sh` fits a smoothing-spline model with AFNI's Profile Tracking Analysis (PTA; Chen et al., 2021, *NeuroImage* 233:117891). Inputs: `d1.tbl` (columns run, layer, value, condition coded ±1) and `p1.tbl` (prediction grid). Outputs: `d1-stat.txt` (effects of layer, layer × condition, and run) and `d1-prediction.txt` (fitted profiles with standard errors). This is a worked example of the framework, not a final result for this dataset.

### 5.5 `Alignment/`

- `07_APPA.sh`: AP/PA distortion estimation with `3dQwarp -plusminus` (restricted to the phase-encoding axis) → `blip_warp_*`, distortion-corrected `EPI.nii`.
- `08_regiser_with_anat.sh`: ANTs registration of `EPI.nii` to `T1.nii`. Starts from `initial_matrix.txt` (ITK-SNAP manual alignment), then rigid and SyN stages weighted by `moma.nii.gz`; output `registered_applied.nii`. Background: https://layerfmri.com/2019/02/11/high-quality-registration/

### 5.6 `T1234/` (distortion-matched T1-weighted EPI)

- `01_MOCO_T1234_SPACE.sh`: motion correction across the 4 volumes of each inversion time (AFNI). Index 100 = AP, 101 = PA.
- `02_T1_prep_SPACE.sh`: averages, `INV1/INV2` ratio (`UNI`), `LN_MP2RAGE_DNOISE`, SPM bias correction, AP/PA distortion estimation, and a warp that maps the anatomy into the distortion space of the functional data (scaled by the ratio of effective echo spacings, 0.28 / 0.09214 ms).
- `final_result.nii`: the result. `processed_data.zip`: intermediates. `FreeSurfer_output.zip`: FreeSurfer run on this contrast.

### 5.7 `structural_reference/`

Defaced anatomical images (§2.2), `UNI_denoised.nii` and `UNI_border_enhance.nii` (MP2RAGE UNI after background denoising and border enhancement), `mask_MP2RAGE.nii` (defacing mask), and `remove_face.sh`.

### 5.8 `Brain_Voyager/`

Can be opened with the free BrainVoyager EDU version. Install `eduexdat.bin` / `Layer-fMRI-Course-CMRR-2025-data-reg-update.bin.zip` as instructed in the BrainVoyager video.

| Subfolder | Content |
|---|---|
| `niftis_bold/` | BOLD runs in BIDS-like naming (`sub-demo_run-0X_bold.nii.gz` + JSON + `_events.tsv`), PA reference `sub-demo_bold_pa`, BrainVoyager FMR/STC files, across-run motion correction matrices (`Run-X-to-Run-Y_*_3DMC.sdm`), protocol `.prt` files, design matrices, the 4-run average (`AVG_N-4*`), and the event-related average (`*.avg`) |
| `niftis_vaso-nulled/` | Nulled (VASO) runs in the same layout |
| `nifti-vaso/` | BOLD-corrected VASO averaged over runs 3–6 from LayNii (`VASO_interp_LN_average_4-runs`) |
| `niftis_anat/` | MP2RAGE UNI (defaced, skull-stripped), DNN tissue segmentation, AC-PC 0.3 mm iso volumes (`*_ISO-0.3_ACPC.vmr`), MNI volumes, WM/GM meshes (`*.srf`), cortical thickness map, V1 regions of interest (`Visual-Areas.voi`, `Visual-Area-2_{3,9}-bins.voi`), and transformation files (`*.trf`) |
| `Coreg-files/` | Initial alignment (`_IA.trf`) and boundary-based registration (`_BBR_FA.trf`) of the run 3–6 average to the MP2RAGE |
| `sub-demo_Avg-4runs-03-to-06_bold_AP_undist/` | Distortion-corrected (COPE) average of runs 3–6 |
| `sub-demo_MP2RAGE_UNI_defaced_reframed_tissue-probs-slow.vmp` | Pre-computed DNN tissue probabilities (to skip the slow segmentation step) |

BrainVoyager name codes: `3DMCTS` = 3D motion correction, `R4S3` = reference volume 4, first 3 volumes skipped, `THPGLMF11c` = temporal high-pass with a GLM-Fourier basis of 11 cycles, `ART` = artefact handling, `undist` = distortion-corrected.

Pipeline (see the BrainVoyager video): DNN segmentation of the MP2RAGE → AC-PC, 0.3 mm iso → across-run motion correction of runs 3–6 (reference run 3) → COPE distortion correction with the PA scan → BBR registration to the WM meshes → VTC in 0.6 mm AC-PC space → GLM → equivolume layering with depth grid lines (Laplace-based) in V1 (3 or 10 depth bins) → layer profiles.

### 5.9 `Freesurfer/`

| Item | Content |
|---|---|
| `recon/` | `recon-all -hires` (FreeSurfer 7.4) output for the bias-corrected 0.75 mm MPRAGE, with no manual edits |
| `structural_reference/` | `defaced_S15_MPRAGE_UP_0p75_e1` and its SPM bias-corrected version (`_SPM_0p001_20`: bias regularisation 0.001, FWHM 20 mm) with SPM tissue classes (GM, WM, CSF, bone, other) |
| `S*_magnitude1.nii.gz` | The 6 VASO/BOLD run pairs |
| `other/design.fsf`, `other/design.txt` | FSL FEAT template (smoothing 0) and block timing |
| `other/reg_init.lta` | Initial registration of the fMRI to the anatomy for `bbregister` |

Pipeline scripts (`PIPELINE.sh`, `mc_fmri.sh`, `detrend.sh`, `avg_zstat.sh`, `surfSM_demo.sh`, `expert_075.txt`) are in the separate `FreeSurfer/` folder; see its README. Steps: `recon-all -hires` with `expert_075.txt` → 11 equidistant surfaces between white and pial (`mris_expand`) → per-run motion correction and detrending → FEAT GLM → `bbregister` → `mri_vol2surf` onto each depth → across-run z-statistic averaging with degrees-of-freedom weighting → optional intracortical smoothing (`mris_smooth_intracortical`, Blazejewska et al., 2019, *NeuroImage* 189:601–614).

### 5.10 `show_room/`

Example images of the expected results: VASO and BOLD maps at voxel (138, 42, 9), a BOLD time course, positive and negative response areas, and an animation comparing contrasts.

### 5.11 `other_datasets_worth_browsing/`

Other datasets for comparing data quality and noise properties:

| Folder | Content |
|---|---|
| `0.3mm_data/` | 0.3 mm BOLD, 18 slices, to show the limits of resolution |
| `CMRR_2DMB/` | 2D multiband BOLD (one run from Kay et al., 2019) |
| `MGH_2D_DPG_FLEET/` | 0.8 mm 2D EPI with FLEET reference, R = 5 |
| `Philips/` | Philips EPI data with its different noise pattern |
| `Whole_brain_BOLD_VASO/` | Whole-brain VASO and BOLD |

Each folder includes the corresponding paper or abstract.

---

## 6. Known issues

Several scripts have bugs or mismatched labels. They are listed with suggested fixes in [`KNOWN_ISSUES.md`](KNOWN_ISSUES.md). The most important one: the block onset list in the AFNI GLM scripts contains `650.58` where it should contain `560.58`.

## 7. Citation and license

Data are released under CC BY 4.0. Please cite the dataset (https://doi.org/10.5281/zenodo.17298901) and the papers for the software you use (LayNii, AFNI, BrainVoyager, FreeSurfer, NORDIC, ANTs, PTA).

## 8. Acknowledgements

Analysis experts: Renzo Huber (LayNii/AFNI), Rainer Goebel (BrainVoyager), Anna Blazejewska and Jonathan Polimeni (FreeSurfer). Thanks to Omer Faruk Gulban (LayNii), Lasse Knudsen (NORDIC wrapper), Paul Taylor (AFNI slab motion correction), Gang Chen (PTA), and the course organisers Jonathan Polimeni, Renzo Huber and Luca Vizioli.
