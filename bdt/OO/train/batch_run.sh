#!/bin/bash

echo
echo "Bash script started"
date

START_TIME=$SECONDS

export INDEX=${SLURM_ARRAY_TASK_ID}

PROJECT_DIR=/lustre/alice/users/lubynets/bdtoo

MODEL_NAME=models2

WORK_DIR=$PROJECT_DIR/workdir
OUTPUT_DIR=$PROJECT_DIR/outputs_train/$MODEL_NAME
LOG_DIR=$OUTPUT_DIR/log
BATCH_LOG_DIR=$PROJECT_DIR/log

mkdir -p $OUTPUT_DIR/model/$INDEX
mkdir -p $OUTPUT_DIR/out/$INDEX
mkdir -p $LOG_DIR/out
mkdir -p $LOG_DIR/error
mkdir -p $LOG_DIR/jobs
mkdir -p $LOG_DIR/configs

CONFIG_DIR=$PROJECT_DIR/config
export CONFIG_FILE=config_Training_Lc_cent_0_100.template.yml
export MACRO_DIR=$PROJECT_DIR/macro
export MACRO_NAME=MLClassification_onnx.py

PT_RANGES=('1' '2' '3' '4' '6' '8' '12' '24')
BKG_MULTS=('10' '5' '5' '2' '1' '1' '1')
PT_LO=${PT_RANGES[$(($INDEX-1))]}
PT_HI=${PT_RANGES[$INDEX]}

mkdir -p $WORK_DIR/$INDEX
cd $WORK_DIR/$INDEX
cp $CONFIG_DIR/$CONFIG_FILE .

sed -i "s/PT_MIN_TO_BE_REPLACED/$PT_LO/g" $CONFIG_FILE
sed -i "s/PT_MAX_TO_BE_REPLACED/$PT_HI/g" $CONFIG_FILE
sed -i "s/BKG_MULT_TO_BE_REPLACED/${BKG_MULTS[$(($INDEX-1))]}/g" $CONFIG_FILE

apptainer shell /lustre/alice/users/lubynets/singularities/bdt.sif << \EOF
source /usr/local/install/bin/thisroot.sh

python3 $MACRO_DIR/$MACRO_NAME $CONFIG_FILE --train >& log_$INDEX.txt

EOF
# EOF to trigger the end of the singularity command

mv *pdf $OUTPUT_DIR/out/$INDEX
mv log* $LOG_DIR/jobs
mv $BATCH_LOG_DIR/out/$INDEX.out.log $LOG_DIR/out
mv $BATCH_LOG_DIR/error/$INDEX.err.log $LOG_DIR/error
cp $MACRO_DIR/$MACRO_NAME $LOG_DIR
mv $CONFIG_FILE $LOG_DIR/configs/$INDEX.$CONFIG_FILE
mv * $OUTPUT_DIR/model/$INDEX
cp /lustre/alice/users/lubynets/batch/bdt/OO/train/*sh $LOG_DIR

# cd ..
# rm -r $INDEX

echo
echo "Bash script finished successfully"
date

FINISH_TIME=$SECONDS
echo
echo "elapsed time " $(($(($FINISH_TIME-$START_TIME))/60)) "m " $(($(($FINISH_TIME-$START_TIME))%60)) "s"
