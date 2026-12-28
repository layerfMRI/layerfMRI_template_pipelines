# FreeSurfer pipeline scripts for laminar fMRI

Scripts used by Anna Blazejewska and Jonathan Polimeni to analyse the template dataset with FreeSurfer surfaces, shown at the CMRR layer-fMRI course (October 14, 2025). Video: https://www.youtube.com/watch?v=ACMCMQadYaM

Data for these scripts are in `as_shared/Freesurfer/` (pre-computed `recon/`, bias-corrected MPRAGE, FEAT design, registration initialisation). These scripts are not yet part of the Dataverse release.

## Requirements

FreeSurfer 7.4 (incl. `mc-afni2`, which needs AFNI), FSL (FEAT, `fsl_glm`, `fslmaths`, `ttoz`), optionally SPM for bias correction. Run in bash on Linux; see the macOS notes below.

## Files

| File | Purpose |
|---|---|
| `PIPELINE.sh` | Main walkthrough. Meant to be run section by section with visual checks in Freeview, not end to end. |
| `expert_075.txt` | `recon-all` expert options for 0.75 mm data (`mris_inflate -n 100`). |
| `mc_fmri.sh` | Motion correction of one run to its middle volume (`mc-afni2`); also saves that middle volume for registration. Output: `*_mc.nii.gz`, `*_<N>frame.nii.gz`. |
| `detrend.sh` | Linear detrending with `fsl_glm`, mean added back. Output: `*_dt.nii.gz`. |
| `avg_zstat.sh` | Registers each run's FEAT `cope1`, `varcope1` and `zstat1` to the anatomy and combines them across runs into `gzstat1.nii.gz`, with summed degrees of freedom. |
| `surfSM_demo.sh` | Demo of intracortical smoothing with `mris_smooth_intracortical` (Blazejewska et al., 2019, *NeuroImage* 189:601–614). |

## Steps in `PIPELINE.sh`

1. **Anatomy.** SPM bias correction (bias regularisation 0.001, FWHM 20 mm), then `recon-all -all -hires -expert expert_075.txt` on the 0.75 mm MPRAGE. Both are already done; outputs are in `as_shared/Freesurfer/recon/`. Commands for re-running after manual edits of `brainmask.mgz` or `wm.mgz` are included as comments.
2. **Depth surfaces.** `mris_expand -thickness -n 10` creates 11 surfaces (`lh.mid000` = white … `lh.mid010` = pial) with vertex correspondence across depths.
3. **Per run.** Motion correction (`mc_fmri.sh`) → detrending (`detrend.sh`) → FEAT GLM with `design.fsf`, no spatial smoothing. The last 2 noise volumes must be removed first.
4. **Registration.** Initialise from `other/reg_init.lta` (or manually with `tkregister2`), then `bbregister --bold`. The anatomy comes from a different session, so the scanner header alone is not a reliable start.
5. **Projection.** `mri_vol2surf` maps the time series and `zstat1` to all 11 surfaces. No volume resampling of the fMRI data.
6. **Across runs.** `avg_zstat.sh` → `ZDIR/gzstat1.nii.gz`, projected to all surfaces.
7. **Optional smoothing.** `mris_smooth_intracortical` on the mid-depth surface, mainly for visualisation and ROI definition.

## Before running

Edit `SUBJECTS_DIR`, `SUBJECT`, `FUNC`, `SCRIPT_PATH` and the run name (`f0`) at the top of `PIPELINE.sh`; they point to the workshop server. Also see items 5–7 and 13 in `as_shared/KNOWN_ISSUES.md`:

- `avg_zstat.sh` has `cd $$1` (should be `cd $1`), and `PIPELINE.sh` passes it 3 of its 4 arguments.
- On macOS, `seq 0 0.1 1` gives the wrong surface names; use `seq -f "%.1f" 0 0.1 1`. `sed -i` needs `sed -i ''`.
- `surfSM_demo.sh` has a typo: `dstance` should be `distance`.
