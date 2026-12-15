#!/bin/bash

echo
echo "Bash script started"
date

START_TIME=$SECONDS

source /lustre/alice/users/lubynets/.export_tokens.sh

export INDEX=${SLURM_ARRAY_TASK_ID}

PROJECT_DIR=/lustre/alice/users/lubynets/tpc

IO_PREFIX=alice/data/2023/LHC23zzf/544013/apass5

WORK_DIR=$PROJECT_DIR/workdir
CONFIG_DIR=$PROJECT_DIR/config
OUTPUT_DIR=$PROJECT_DIR/outputs/${IO_PREFIX}/pidQa/dev2mix
LOG_DIR=$OUTPUT_DIR/log
BATCH_LOG_DIR=$PROJECT_DIR/log

mkdir -p $WORK_DIR/$INDEX
mkdir -p $OUTPUT_DIR
mkdir -p $LOG_DIR/jobs
mkdir -p $LOG_DIR/out
mkdir -p $LOG_DIR/error

cd $WORK_DIR/$INDEX

# export INPUT_FILE=/lustre/alice/users/lubynets/WORKDIR/pidQa/AO2D.superlite.root
export INPUT_FILE=@/lustre/alice/users/lubynets/tpc/filelists/$IO_PREFIX/fst.$INDEX.list

# export CONFIG_FILE=$CONFIG_DIR/configuration.tpcskims.json
# export TREES_TO_SAVE="AOD/TPCTOFSKIMTREE/0,AOD/TPCSKIMV0TREE/0"

export CONFIG_FILE=$CONFIG_DIR/configuration.pidqa.json
export TREES_TO_SAVE="AOD/TPCTOFSKIMTREE/0,AOD/TPCSKIMV0TREE/0"

export OPTIONS="-b --configuration json://$CONFIG_FILE"

## tpcskims
# o2-analysis-lf-strangenesstofpid $OPTIONS | \
# o2-analysis-pid-tof-merge $OPTIONS | \
# o2-analysis-ft0-corrected-table $OPTIONS | \
# o2-analysis-dq-v0-selector $OPTIONS | \
# o2-analysis-multcenttable $OPTIONS | \
# o2-analysis-event-selection-service $OPTIONS | \
# o2-analysis-propagationservice $OPTIONS | \
# o2-analysis-pid-tpc-skimscreation $OPTIONS | \
# o2-analysis-pid-tpc-service $OPTIONS | \
# o2-analysis-trackselection $OPTIONS \

apptainer shell -B /lustre -B /scratch /lustre/alice/containers/singularity_base_o2compatibility.sif << \EOF
alienv -w /scratch/alice/lubynets/alice/sw enter O2Physics::latest
o2-analysis-pid-tpc-qa $OPTIONS | \
o2-analysis-multcenttable $OPTIONS | \
o2-analysis-event-selection-service $OPTIONS | \
o2-analysis-propagationservice $OPTIONS | \
o2-analysis-trackselection $OPTIONS | \
o2-analysis-ft0-corrected-table $OPTIONS | \
o2-analysis-pid-tpc-service $OPTIONS \
--aod-file $INPUT_FILE \
--aod-writer-keep $TREES_TO_SAVE \
--shm-segment-size 16000000000 >& log_$INDEX.txt

EOF
# EOF to trigger the end of the singularity command

rm network.onnx QAResults.root
mv dpl-config.json dpl-config.$INDEX.json
mv AnalysisResults.root $OUTPUT_DIR/AnalysisResults.$INDEX.root
mv AnalysisResults_trees.root $OUTPUT_DIR/AO2D.$INDEX.root
mv *json $LOG_DIR/jobs
mv log* $LOG_DIR/jobs
mv $BATCH_LOG_DIR/out/$INDEX.out.log $LOG_DIR/out
mv $BATCH_LOG_DIR/error/$INDEX.err.log $LOG_DIR/error

cd ..
rm -r $INDEX

mkdir -p $WORK_DIR/success
cd $WORK_DIR/success
if [ -f $OUTPUT_DIR/AO2D.$INDEX.root ]
then
touch index_${INDEX}
fi

if [ ! -f $WORK_DIR/env.txt ]; then
echo "$LOG_DIR" > $WORK_DIR/env.txt
fi

echo
echo "Bash script finished successfully"
date

FINISH_TIME=$SECONDS
echo
echo "elapsed time " $(($(($FINISH_TIME-$START_TIME))/60)) "m " $(($(($FINISH_TIME-$START_TIME))%60)) "s"
