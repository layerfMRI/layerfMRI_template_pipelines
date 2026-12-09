#!/bin/bash

# this is a file that keeps commands ready to be copy-pasted to a server terminal
# it is not meant to be run as a script



module load afni
module load laynii
module load itksnap

naxos2:/export/raid1/Workshop2025

cd /export/raid1/Workshop2025
wget https://www.dropbox.com/scl/fo/xx72q9om8tx2lg785j9ux/ADBT4UmsvyEd2_UKCJhCeag?rlkey=n7i91qrasicp4m6npub22xt3y&st=s51cf212&dl=1
wget https://www.dropbox.com/scl/fi/6ybwkzpqzhpcdc7pj4zws/data_add.zip?rlkey=0gs8dfzjfl5t604ctcqucftsc&dl=1  
unzip data_add.zip
unzip CMRR2015.zip