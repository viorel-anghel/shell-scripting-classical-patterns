#!/bin/bash

if [ "$1" ]
then
  CONFIG_FILE="$1"
else
  echo "$0 requires an argument: the backup configuration file"
  exit 1
fi

if [ ! -r "$CONFIG_FILE" ]
then
  echo "unable to read the config file $CONFIG_FILE"
  exit 2
fi

SSH_KEY=~/.ssh/backup-rsa
DEST_DIR=~/backups
RSYNC_ARGS="-avz --delete"

# define a function for one host - one dir
function backup_one_dir() {
  # we pass no arguments, just using the global variables

  local_dir="$DEST_DIR/$SERVER$src_dir"
  echo "### $SERVER $SSH_USER $PORT $src_dir $local_dir"

  # before rsync, make sure we have the local folder
  mkdir -p ${local_dir} || exit 3

  echo RUN rsync -e \"ssh -l $SSH_USER -p $PORT -i $SSH_KEY\" $RSYNC_ARGS  $SERVER:${src_dir}/ ${local_dir}/
  echo
}

cat "$CONFIG_FILE" | while read line
do
  # skip comment lines
  echo $line  | grep -q '^#' && continue

  set -- $line
  SERVER=$1
  # skip blank lines
  [ "$SERVER" ] || continue

  PORT=$2
  # not enough arguments on line
  [ "$PORT" ] || continue

  SSH_USER=$3
  # not enough arguments on line
  [ "$SSH_USER" ] || continue

  # shift and drop the first 3 arguments. see help shift
  shift 3

  # now in the remaining arguments we have the list of directories
  for src_dir in $*
  do
    # no arguments, global variables are defined
    backup_one_dir
  done # each dir

done # each server
