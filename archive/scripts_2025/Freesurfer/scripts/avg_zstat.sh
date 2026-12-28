#!/bin/bash -p

#1: path to the functional data directory, where feat result directories live
#2: stem
#3: list of run id numbers
#4: out_dir

stem=$1/$2
RUNS=$3
ZDIR=$4

suff=_mc_dt.feat
old=$(pwd)
cd $$1

# apply registration to stats in volume space
for run in $RUNS; do
  	lta_convert --inreg ${stem}${run}_mc_dt_register.dat --outlta ${stem}${run}_mc_dt_reg.lta --src ${stem}${run}_mc_dt.nii.gz --trg ${stem}${run}_reg.nii.gz
    for stat in zstat1 varcope1 cope1; do
        mri_convert -at ${stem}${run}_mc_dt_reg.lta ${stem}${run}${suff}/stats/${stat}.nii.gz ${stem}${run}${suff}/stats/${stat}_reg.nii.gz -rt cubic
    done
done

# merge stats across all runs
for stat in zstat1 varcope1 cope1; do
    statlist=()
    for run in $RUNS; do
        statlist=(${statlist[*]} ${stem}${run}${suff}/stats/${stat}_reg.nii.gz)
    done
    fslmerge -t $ZDIR/G${stat}.nii.gz ${statlist[*]}
done


N=`mri_info --nframes $ZDIR/Gcope1.nii.gz` # number of runs

# merging across runs with taking dof into account
fslmaths $ZDIR/Gcope1.nii.gz -Tmean $ZDIR/gcope1.nii.gz
fslmaths $ZDIR/Gvarcope1.nii.gz -Tmean -mul ${N} -div ${N} -div ${N} $ZDIR/gvarcope1.nii.gz

Gdof=0
for run in $RUNS; do
    Gdof=$(( $Gdof + `cat ${stem}${run}${suff}/stats/dof` ))
done

ttoz -zout $ZDIR/gzstat1.nii.gz $ZDIR/gvarcope1.nii.gz $ZDIR/gcope1.nii.gz ${Gdof}

cd $old

