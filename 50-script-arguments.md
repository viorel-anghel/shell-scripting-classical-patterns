# Passing arguments to shell scripts

As I mentioned before, in a shell script you can access the
*positional parameters* with `$1` (first parameter), `$2`, etc.
If you want to create nice programs with *options*, i.e., parameters such as `-v` or `--help`,
you can use the external `getopt` or the Bash internal `getopts`.

I used to do that, but nowadays I find it heavy: it can turn a simple one-page
script into a three-page script that spends most of its time handling options, 
hiding its real functionality.

I think the clearest way to handle options and parameters is to rely on 
externally defined environment variables,
most of them having default values. Sort of like with Docker containers.

Some examples:

Instead of having `-v` for verbose mode and `--dry-run` for a dry run,
and trying to handle those arguments,
you can use the variables `VERBOSE` and `DRY_RUN` and check them inside the script:

```
# [...]
if [ "$VERBOSE" ]
then
  # do something if VERBOSE is set
  :
fi

if [ "$DRY_RUN" ]
then
  # do something if DRY_RUN is set
  :
fi

#####
# call the script with:
# ./my-shell-script
# VERBOSE=1 ./my-shell-script
# DRY_RUN=1 ./my-shell-script
```

To give a variable a default value, while still letting the caller override it:
```
[ "$BACKUP_LOCATION" ] || BACKUP_LOCATION="/backup"
```
Read this as *if the variable is set, OR else set it* — in more words:
test whether `BACKUP_LOCATION` is defined and has non-zero length; 
if that returns false, set it to `/backup`.

Then you can call the script with or without that variable
defined on the command line, as above.

Also note Bash has a dedicated syntax instead of my form, 
but I was never able to remember it:
```
: "${BACKUP_LOCATION:=/backup}"
```

To require the user to set a variable on the command line:
```
if [ ! "$RUN" ]
then
  print_help   # call a function explaining all possible variables and values
  echo "Fatal error: you must run this script with:"
  echo "    RUN=step1 $0"
  exit 1
fi
```

---

[Back to Table of Contents](05-TOC.md)
