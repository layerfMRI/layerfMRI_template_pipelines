## initial setup --------------------------------------------

#TODO: export subjects directory
export SUBJECTS_DIR=/data

SUBJECT=user14  #data
RECON=recon
FUNC=
ANAT=structural_reference

#TODO: paths to scripts 
SCRIPT_PATH=/home/user14@cmrr.umn.edu/scripts

## anatomical data ###########################################################

# anatomical input data
#TODO: insert the name of the input file
a0=defaced_S15_MPRAGE_UP_0p75_e1.nii.gz

# bias correction (SPM) ----------------------------------------------------------------------------------------
# already performed with the parameters below, see the outputs
biasreg=0.001
biasfwhm=20

# LONG: FreeSurfer surface reconstruction (may take several hours to run) --------------------------------------------
# already performed, see the outputs
#recon-all -subject $SUBJECT/${RECON} -all -hires -i ${a0/.nii.gz/_SPM_${biasreg/./p}_${biasfwhm}.nii.gz} -expert ${SCRIPT_PATH}/expert_075.txt # to parallel: -openmp 4

# CHECK: the results with brainmask and white segmentation - you can perform manual segmentation
freeview $SUBJECTS_DIR/$SUBJECT/$RECON/mri/orig.mgz $SUBJECTS_DIR/$SUBJECT/$RECON/mri/brainmask.mgz  \
-f $SUBJECTS_DIR/$SUBJECT/$RECON/surf/lh.pial:edgecolor=red \
-f $SUBJECTS_DIR/$SUBJECT/$RECON/surf/rh.pial:edgecolor=red \
-f $SUBJECTS_DIR/$SUBJECT/$RECON/surf/lh.white:edgecolor=yellow \
-f $SUBJECTS_DIR/$SUBJECT/$RECON/surf/rh.white:edgecolor=yellow 


# OPTIONAL & potentially LONG: after manual corrections of the segmentation --------------------------------------------
# refer to:  surfer.nmr.mgh.harvard.edu/fswiki/recon-all
# check recon/mri/extras directory for example manually corrected masks
	
# after manual edits of brainmask.mgz: regenerate pial surface, all later steps
#recon-all -subject $SUBJECT/$RECON -autorecon2-pial -hires -expert ${SCRIPT_PATH}/expert_075.txt # to parallel: -openmp 4
#recon-all -subject $SUBJECT/$RECON -autorecon3 -hires -expert ${SCRIPT_PATH}/expert_075.txt # to parallel: -openmp 4

# after manual edits of wm.mgz: regenerate white surface, pial surface, all later steps
#recon-all -subject $SUBJECT/$RECON -autorecon2-wm -hires -expert ${SCRIPT_PATH}/expert_075.txt # to parallel: -openmp 4
#recon-all -subject $SUBJECT/$RECON -autorecon3 -hires -expert ${SCRIPT_PATH}/expert_075.txt # to parallel: -openmp 4
		
# generate a family of surfaces: 11 total, 9 intermediate ones between white and pial -----------------------------
old_dir=$(pwd)
cd ${SUBJECTS_DIR}/${SUBJECT}/${RECON}/surf/  

for hemi in lh rh; do
  mris_expand -a 1 -s 0.05 -n 10 -thickness ${hemi}.white 1 ${hemi}.mid 
done
cd $old_dir

# CHECK: surface family subset
freeview -v  $SUBJECTS_DIR/$SUBJECT/$RECON/mri/orig.mgz \
-f $SUBJECTS_DIR/$SUBJECT/$RECON/surf/lh.mid000 -f $SUBJECTS_DIR/$SUBJECT/$RECON/surf/lh.mid005 -f $SUBJECTS_DIR/$SUBJECT/$RECON/surf/lh.mid010 \
-f $SUBJECTS_DIR/$SUBJECT/$RECON/surf/rh.mid000 -f $SUBJECTS_DIR/$SUBJECT/$RECON/surf/rh.mid005 -f $SUBJECTS_DIR/$SUBJECT/$RECON/surf/rh.mid010 
	  

## functional data ###########################################################
# run below section for each of fMRI runs; you can use 'for' loops to speed it up

#TODO: change the name of the input file
f0=S27_VASO_fMRI_AP_run4_bold_magnitude1.nii.gz

# the last two frames are noise frames for NORDIC - cut them out for analysis - already done
#fslroi $f0 $f0 0 200

# motion correction to middle volume of the run
cd $SUBJECTS_DIR/$SUBJECT
${SCRIPT_PATH}/mc_fmri.sh $f0
f1=${f0/.nii.gz/_mc.nii.gz}

# linear detrending
${SCRIPT_PATH}/detrend.sh $f1
f2=${SUBJECTS_DIR}/${SUBJECT}/S27_VASO_fMRI_AP_run4_bold_magnitude1_mc_dt.nii.gz

# GLM in volume space (feat, FSL) --------------------------------------------

name=$(basename "$f2"); name="${name%.*.*}"	
id=$(echo $name | awk -F_ '{print $5}')
tmp_cfg=${SUBJECTS_DIR}/${SUBJECT}/${FUNC}/$name.fsf
time=${SUBJECTS_DIR}/${SUBJECT}/other/design.txt
out_dir=${SUBJECTS_DIR}/${SUBJECT}/${FUNC}/$name.feat
CF=${SUBJECTS_DIR}/${SUBJECT}/other/design.fsf
	
# prepare config file from generic (NOTE: smoothing is set to 0 ):
cat ${CF} | sed -e "s,set feat_files(1).*,set feat_files(1) \"$f2\","\
| sed "s,set fmri(outputdir).*,set fmri(outputdir) \"$out_dir\","\
| sed "s,set fmri(custom1).*,set fmri(custom1) \"$time\","  > $tmp_cfg;

# run feat
feat $tmp_cfg

#CHECK: open $out_dir/report.html

# registration of fMRI data to anatomical --------------------------------------------

# mid-frame to be registered
f0=S27_VASO_fMRI_AP_run4_bold_magnitude1.nii.gz

frame=$(echo ${f0/.nii.gz/_???frame.nii.gz})
init=${f0/.nii.gz/_mc_dt_init.dat}

# OPTION 1 (for patient and determined)
# manual initialization: to a frame of fMRI run to which the motion correction was performed, middle one in this case
#tkregister2 --s ${SUBJECT}/${RECON} --mov $frame --surf white --reg ${init}.dat --regheader --2

# OPTION 2 (for less patient)
RI=${SUBJECTS_DIR}/${SUBJECT}/other/reg_init.lta
lta_convert --inlta $RI --outreg $init --src $frame --trg ${SUBJECTS_DIR}/${SUBJECT}/${RECON}/mri/orig.mgz
sed -i '/subject-unknown/c\'"$SUBJECT/$RECON" $init

# automatic registration 
CON='--bold' #bold
	
reg=${f0/.nii.gz/_mc_dt_register.dat}
output=${f0/.nii.gz/_reg.nii.gz}
bbregister --mov ${frame} --reg ${reg} $CON --init-reg ${init} --o ${output} --s ${SUBJECT}/${RECON}  --epi-mask

#CHECK: bbregister prints out the command to use to look at the results

#  projection of func data onto surfaces (all 11, including intermediate ones) --------------------------------------------
MAP_SURF_DIR=${SUBJECTS_DIR}/${SUBJECT}/${FUNC}/map_surf
mkdir ${MAP_SURF_DIR}

f2=${f0/.nii.gz/_mc_dt.nii.gz} 
reg=${f0/.nii.gz/_mc_dt_register.dat}
name=$(basename "$f2"); name="${name%.*.*}"

for i in $(seq 0 0.1 1); do 
  lab=0${i/./}
  mri_vol2surf --mov $f2 --out $MAP_SURF_DIR/lh.${name}.mid${lab}.mgz --reg $reg --surf mid$lab --hemi lh
  mri_vol2surf --mov $f2 --out $MAP_SURF_DIR/rh.${name}.mid${lab}.mgz --reg $reg --surf mid$lab --hemi rh 
done;	

# CHECK: viewing on inflated surface thanks to topological correspondence in the surface family
freeview -f ${SUBJECTS_DIR}/${SUBJECT}/${RECON}/surf/lh.inflated:overlay=$MAP_SURF_DIR/lh.${name}.mid005.mgz \
-f ${SUBJECTS_DIR}/${SUBJECT}/${RECON}/surf/rh.inflated:overlay=$MAP_SURF_DIR/rh.${name}.mid005.mgz --viewport 3d --layout 1 


# 1 run: z-statistic projection onto 11 surfaces --------------------------------------------

f2=${f0/.nii.gz/_mc_dt.nii.gz}
reg=${f0/.nii.gz/_mc_dt_register.dat}
name=$(basename "$f2"); name="${name%.*.*}"
out_dir=${SUBJECTS_DIR}/${SUBJECT}/${FUNC}/$name.feat	
Z_SURF_DIR=$out_dir/map_surf
mkdir ${Z_SURF_DIR}

for i in $(seq 0 0.1 1); do 
  lab=0${i/./}
  mri_vol2surf --mov $out_dir/stats/zstat1.nii.gz --out $Z_SURF_DIR/lh.zstat1.mid${lab}.mgz --reg $reg --surf mid$lab --hemi lh
  mri_vol2surf --mov $out_dir/stats/zstat1.nii.gz --out $Z_SURF_DIR/rh.zstat1.mid${lab}.mgz --reg $reg --surf mid$lab --hemi rh 
done;
			
# CHECK
freeview -f ${SUBJECTS_DIR}/${SUBJECT}/${RECON}/surf/lh.inflated:overlay=$Z_SURF_DIR/lh.zstat1.mid005.mgz \
-f ${SUBJECTS_DIR}/${SUBJECT}/${RECON}/surf/rh.inflated:overlay=$Z_SURF_DIR/rh.zstat1.mid005.mgz --viewport 3d --layout 1 


# averaging feat stats maps over all runs  -------------------------

RUNS="" 
for l in $SUBJECTS_DIR/$SUBJECT/$FUNC/*bold_magnitude1_mc_dt.nii.gz; do
  name=$(basename "$l"); name="${name%.*.*}"	
  id=$(echo $name | awk -F'_mc_dt' '{print $1}')
  RUNS=$RUNS" "$id 
done;

ZDIR=$SUBJECTS_DIR/$SUBJECT/$FUNC/ZDIR
mkdir ${ZDIR}

# parameters: path with feat output directories, filename stem, list of run ids, output directory 
$SCRIPT_PATH/avg_zstat.sh $SUBJECTS_DIR/$SUBJECT/$FUNC "$RUNS" $ZDIR

# savg z-statistic projection onto 11 surfaces --------------------------------------------
mkdir $ZDIR/surf
for i in $(seq 0.0 0.1 1); do 
  lab=0${i/./}
  mri_vol2surf --mov $ZDIR/gzstat1.nii.gz --out $ZDIR/surf/lh.$lab.zstat1.nii.gz --surf mid$lab --hemi lh --regheader $SUBJECT/$RECON;
  mri_vol2surf --mov $ZDIR/gzstat1.nii.gz --out $ZDIR/surf/rh.$lab.zstat1.nii.gz --surf mid$lab --hemi rh --regheader $SUBJECT/$RECON;
done;

# CHECK:
freeview -f $SUBJECTS_DIR/$SUBJECT/$RECON/surf/lh.inflated:overlay=$ZDIR/surf/lh.000.zstat1.nii.gz:overlay=$ZDIR/surf/lh.002.zstat1.nii.gz:overlay=$ZDIR/surf/lh.004.zstat1.nii.gz:overlay=$ZDIR/surf/lh.006.zstat1.nii.gz:overlay=$ZDIR/surf/lh.008.zstat1.nii.gz:overlay=$ZDIR/surf/lh.010.zstat1.nii.gz -f $SUBJECTS_DIR/$SUBJECT/$RECON/surf/rh.inflated:overlay=$ZDIR/surf/rh.000.zstat1.nii.gz:overlay=$ZDIR/surf/rh.002.zstat1.nii.gz:overlay=$ZDIR/surf/rh.004.zstat1.nii.gz:overlay=$ZDIR/surf/rh.006.zstat1.nii.gz:overlay=$ZDIR/surf/rh.008.zstat1.nii.gz:overlay=$ZDIR/surf/rh.010.zstat1.nii.gz \
--viewport 3d --layout 1 


### surface-based smoothing ----------------------------------------
# example with distance weights, see more in surfSM_demo.sh

for hemi in lh rh; do
  mris_smooth_intracortical --surf_dir ${SUBJECTS_DIR}/$SUBJECT/$RECON/surf/ --surf_name $hemi.mid005 \
  --overlay_dir  $ZDIR/surf --overlay_name $hemi.005.zstat1.nii.gz \
  --tan-size 1 --tan-weights distance \
  --output_dir $ZDIR/surf  --output_name $hemi.005.zstat1.nb1dist.mgz
done

# CHECK:
freeview -f $SUBJECTS_DIR/$SUBJECT/$RECON/surf/lh.inflated:overlay=$ZDIR/surf/lh.005.zstat1.nii.gz:overlay=$ZDIR/surf/lh.005.zstat1.nb1dist.mgz \
-f $SUBJECTS_DIR/$SUBJECT/$RECON/surf/rh.inflated:overlay=$ZDIR/surf/rh.005.zstat1.nii.gz:overlay=$ZDIR/surf/rh.005.zstat1.nb1dist.mgz --viewport 3d --layout 1 

