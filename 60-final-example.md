# A complete and commented example

Now that you have seen the most important patterns in shell scripting, 
let's create an (almost) complete backup script.

Let's say you want to create a backup program and you have multiple hosts that you can SSH into,
with a dedicated ssh key without a passphrase (to be able to do the backups unattended). 
On some hosts, you need to SSH as root, 
on some others you have a dedicated user. Some of the hosts are running ssh
on non-standard ports. From each host, you need to backup only a selected list of directories.

My configuration file will look something like this:

```
# backup-config file
# columns in order
# host  port  user  dir1...

server1        22    root        /etc /root
server2        6922  backup_user /backup

remote-server  22    root        /etc /root /var/www
```

As you can see, it's all designed around the patterns we discussed:
- reading a file line by line and
- splitting a line into tokens

The backups will be made in the local folder `~/backups`. In fact, we will do no real backups, just print 
some `rsync` commands with arguments. Feel free to verify correctness and adapt this script to your use case.

## The script itself

```
#!/bin/bash

if [ "$1" ]
then
  CONFIG_FILE="$1"
else
  echo "this requires an argument: the backup configuration file"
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
```

## Example output

```
$ bash backup.sh
this requires an argument: the backup configuration file

$ bash backup.sh backup-config 
### server1 root 22 /etc /root/backups/server1/etc
RUN rsync -e "ssh -l root -p 22 -i /root/.ssh/backup-rsa" -avz --delete  server1:/etc/ /root/backups/server1/etc/

### server1 root 22 /root /root/backups/server1/root
RUN rsync -e "ssh -l root -p 22 -i /root/.ssh/backup-rsa" -avz --delete  server1:/root/ /root/backups/server1/root/

### server2 backup_user 6922 /backup /root/backups/server2/backup
RUN rsync -e "ssh -l backup_user -p 6922 -i /root/.ssh/backup-rsa" -avz --delete  server2:/backup/ /root/backups/server2/backup/

### remote-server root 22 /etc /root/backups/remote-server/etc
RUN rsync -e "ssh -l root -p 22 -i /root/.ssh/backup-rsa" -avz --delete  remote-server:/etc/ /root/backups/remote-server/etc/

### remote-server root 22 /root /root/backups/remote-server/root
RUN rsync -e "ssh -l root -p 22 -i /root/.ssh/backup-rsa" -avz --delete  remote-server:/root/ /root/backups/remote-server/root/

### remote-server root 22 /var/www /root/backups/remote-server/var/www
RUN rsync -e "ssh -l root -p 22 -i /root/.ssh/backup-rsa" -avz --delete  remote-server:/var/www/ /root/backups/remote-server/var/www/

```

## After running it

Some local directories will be created, in a tree like this:

```
$ tree backups/

backups/
├── remote-server
│   ├── etc
│   ├── root
│   └── var
│       └── www
├── server1
│   ├── etc
│   └── root
└── server2
    └── backup
```



---

[Back to Table of Contents](05-TOC.md)
