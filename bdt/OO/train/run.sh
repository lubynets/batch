#!/bin/bash
date

LOGDIR=/lustre/alice/users/$USER/bdtoo/log
mkdir -p $LOGDIR/out
mkdir -p $LOGDIR/error

WORK_DIR=/lustre/alice/users/$USER/bdtoo/workdir

A_LOW=1
A_HIGH=7

# TIME_LIMIT=22:55:00 PARTITION=long
TIME_LIMIT=08:00:00 PARTITION=main,long
# TIME_LIMIT=00:20:00 PARTITION=debug

A=$A_LOW-$A_HIGH

echo "Array " $A
sbatch --job-name=bdt \
       --mem 32G \
       -t $TIME_LIMIT \
       --partition $PARTITION \
       --output=$LOGDIR/out/%a.out.log \
       --error=$LOGDIR/error/%a.err.log \
       -a $A \
       -- $PWD/batch_run.sh

date
