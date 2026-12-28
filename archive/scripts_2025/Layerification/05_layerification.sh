#!/bin/bash


######################################################
### After the rim file is generated  #################
### we can convert it to layers  #####################
######################################################

# it uses LayNii version V2.0 and higher

 LN2_LAYERS -rim rim.nii.gz -nr_layers 10 -equivol


