# The magic of *while read line* loop

In this chapter I will explain the most important shell scripting pattern I like to call
the *while read line* loop. 

Because in shell we are mostly processing text (files or command output), 
we want to do something like this:
```
# on a text file or command output
# read it line by line and 
# for each line
#   do something for that line
#   eventually after splitting it into words
```

Some may use arrays for this but the shell has a better way to do it:
```
cat some-file | while read line
do 
  echo $line
  # do things with $line
done
```

After you finish making fun of *the useless use of cat award*, let's decipher this:
- `line` is just a variable, not a fixed word. You may use anything instead, for example `L`
- `cat` is sending the file to STDOUT
- and the pipe is sending that to `while` which is executing
- `read line` - this reads a line from STDIN, assigns that line to the variable
- and is setting the *exit code* to 0 (true) if successful
- the commands inside the while loop are executed, with variable `$line` set to a line of text
- until `read line` fails at the end of the file, exiting the loop

In this case, the whole stuff may be written like this:
```
while read line
do 
  echo $line
  # do things with $line
done <some-file
```
with the same effect, the `while read` is reading from STDIN which now is redirected. 

I find this to be less readable, especially if the while loop has many lines inside
and this is why I prefer the first variant even if sometimes `cat` is useless. 
Also if instead of a file you are processing a command, you will use the first option:

```
ps -ef | grep apache | while read line
do
  echo $line
  # do something with this information
  # ...
done
```

In this example you list all running processes, select only lines containing `apache`
and then process them one by one. 

(Yes, I know about `pgrep`, I'm just trying to give some examples which may make sense.)

## Troubles in paradise

Even in this case when you are processing a command output, you may want to avoid the pipe
using a modern shell construct (see below). One reason for this is
the pipeline will basically create a new shell and something like this won't work:
```
i=0
ps -ef | while read line
do
  i=$(( $i + 1 ))
  echo "line $i : $line"
done
echo "total lines $i"
```
giving the result `total lines 0`! You need to rewrite it like this:
```
i=0
while read line
do
  i=$(( $i + 1 ))
  echo "line $i : $line"
done < <(ps -ef)
echo "total lines $i"
```
Note in the line `done...` the spacing is important, the first `<` is a normal redirect 
then space separator then 
a process substitution with `<(...)`. See `man bash` -> *Process substitution*.

An uglier option would be to use a temporary file for the variable `i`.
Fortunately, you won't need too often to *export* variables outside the loop.

## Troubles with interactive processing

Let's say you want to do some processing, line by line, but with some sort of user confirmation.
To not overcomplicate things, I'll use one of my favorite kinds of user interaction in shell scripting:
```
echo "type ENTER to continue or CTRL+C to exit"
read tmp
```
So basically you read the variable `tmp`. If the user just hits ENTER, the program will continue,
if the user hits CTRL+C, the program will be interrupted (hopefully you didn't redefine that key).

Armed with this, now you try 
```
ps -ef | while read line
do
  echo " got line : $line"
  
  echo "type ENTER to continue or CTRL+C to exit"
  read tmp
done
```
and you see the screen scrolling fast as before ;-)

Remember the whole while loop has the STDIN redirected and is reading from the pipe, 
and so is the `read tmp`.
One option is to just force the read to read from terminal: `read tmp </dev/tty`
and all is good, you will be asked on every line to continue.

## Troubles with ssh

Let's try this exercise: create a file with some server names or IP addresses where you can do ssh,
one per line. 
Process the file line by line and do ssh on each server and run `hostname; uname -a`. 

First try:
```
cat server-list | while read line
do
  echo $line
  ssh $line "hostname; uname -a"
  echo
done
```
If you have more than one server in the list, you will be surprised to see the loop will run ok but
it will stop after the first iteration.

To find out why, read `man ssh`, specifically this part:

> -n      Redirects stdin from /dev/null (actually, prevents reading from stdin).

This means without `-n` the ssh client will *eat* the whole STDIN on the first iteration! 
Adding `ssh -n ` will solve the problem. 
Another option, in shell scripting style, 
would be to use `ssh ... </dev/null` 
forcing the ssh client to leave STDIN alone.

## Processing (too many) files

When you want to process some files one by one, a normal pattern would be something like:

```
ls -1 *.png | while read line
do
  echo $line
  # process the filename "$line"
done
```

That is vulnerable to the error `Argument list too long` if you have many, many files (like tens of thousands):
the argument list for `ls` will be huge, and the kernel limits the total size of arguments + environment
(ARG_MAX, typically 1–2 MiB depending on the OS).

To avoid this problem you can use the `find` command, something like:
```
find . -maxdepth 1 -type f -iname '*.png' | while read line
do
  echo $line
  # process the filename "$line"
done
```
`find` arguments:
- the first one, `.` — the starting directory for finding files
- `-maxdepth 1` — only one level deep (you may drop this if you want to recurse into all subdirectories)
- `-type f` — search files (not directories, not other types)
- `-iname '*.png'` — case-insensitive name matching (the single quotes prevent the shell from expanding `*.png` before `find` runs)

Inside the while loop, it is sometimes useful to split `"$line"` into directory name, filename, and, when present, the file extension. Read the man pages for `dirname` and `basename` for this.


---

[Back to Table of Contents](05-TOC.md)
