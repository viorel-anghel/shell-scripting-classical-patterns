# Splitting lines

So, when running 
```
cat some-file | while read line
do 
  echo $line
  # do things with $line
done
```
you will sometimes need to split `$line` inside the `while` loop. 

Let me give you an example. A normal `/etc/passwd` file looks like this:
```
root:x:0:0:root:/root:/bin/bash
daemon:x:1:1:daemon:/usr/sbin:/usr/sbin/nologin
bin:x:2:2:bin:/bin:/usr/sbin/nologin
sys:x:3:3:sys:/dev:/usr/sbin/nologin
[...]
vang:x:1000:1000:Viorel Anghel,,,:/home/vang:/bin/bash
```
Let's say you want to process it line by line and count how many users with UID > 0 have the login shell `/bin/bash`. 

First, note that a line contains more than one piece of information. 
You can read about this file format in `man 5 passwd`. For our exercise we just need to understand this:
- on a line, fields are separated by `:`
- the UID is the third field, and the shell is the seventh field

To split a line, we will use the `cut` command (see the previous chapter on useful external commands). 

Let's start:
```
n=0
while read line
do
  user_id=$( echo $line | cut -d: -f3 )
  user_shell=$( echo $line | cut -d: -f7 )
  if [ $user_id -gt 0 -a $user_shell = "/bin/bash"  ]
  then
    n=$(( $n + 1 ))
  fi  
done </etc/passwd  
echo $n
```

There are many other ways to solve this exercise, but what I wanted to highlight here is the use of the `cut` command, 
with `-d:` to denote the separator and `-f3` to denote which field to *cut*.

## When `cut` is not enough

A special case where `cut` does not work is when the tokens are separated by one *or more*
occurrences of the separator:
```
# cut example with : as separator
line="one:two::three:::four"
echo $line | cut -d: -f1
echo $line | cut -d: -f2
echo $line | cut -d: -f3
echo $line | cut -d: -f4

### the result will be
one
two

three
```

If the example above seems unnatural, think about an HTML or Markdown document where you have words separated
by one *or more spaces*: `some text here` is rendered in the same way as `some  text    here`; there is no guarantee
that the words are separated by exactly one space.

Another case is when the command output is formatted in a neat tabular style. For example, this one:
```
$ root@pve01:~# lvs
  LV               VG  Attr       LSize    Pool Origin Data%  Meta%  Move Log Cpy%Sync Convert
  base-100-disk-0  pve Vri---tz-k    8.00g data                                               
  base-101-disk-0  pve Vri---tz-k    4.00m data                                               
  base-101-disk-1  pve Vri---tz-k    8.00g data                                               
  data             pve twi-aotz-- <167.06g             11.02  1.32                            
  root             pve -wi-ao----   50.00g                                                    
  swap             pve -wi-ao----    1.00g                      
[...]
```

For the next examples, I will assume you have a file named `lvs.txt`, similar to the one above. There is an example
[here](lvs.txt).

## Solution: read more variables

If you are interested in a limited number of tokens, you can add more variable names to `read`, for example:
```
cat lvs.txt | while read LV VG Attr Lsize REST
do 
  echo "$LV $VG $Lsize"
  # do things with $LV, $VG, $Lsize, $REST
done
```

## Solution: `sed` to collapse separators into one

Another option would be to collapse one or more separators into a single one, using 
`sed` and a regular expression:
```
$ sed -E 's/[ \t]+/ /g' lvs.txt
 LV VG Attr LSize Pool Origin Data% Meta% Move Log Cpy%Sync Convert
 base-100-disk-0 pve Vri---tz-k 8.00g data 
 base-101-disk-0 pve Vri---tz-k 4.00m data 
 base-101-disk-1 pve Vri---tz-k 8.00g data 
 data pve twi-aotz-- <167.06g 11.02 1.32 
 root pve -wi-ao---- 50.00g 
 swap pve -wi-ao---- 1.00g 
 vm-101-cloudinit pve Vwi-a-tz-- 4.00m data 9.38 
 vm-102-disk-0 pve Vwi-aotz-- 20.00g data 52.44 
 vm-103-disk-0 pve Vwi-aotz-- 100.00g data 3.99 
```
Some quick explanation for this:
- `sed -E` — use extended regular expressions
- `s/.../.../` — in `sed`, this is the standard search and replace
- `g` at the end — global, i.e. do not stop at the first occurrence on the line
- `[ \t]` — character class, matches any single character from the list (in this case space and tab)
- `+` — one or more occurrences of the preceding element

This solution works even if the separators are not whitespace, by adapting the regular expression.

You can read more about regular expressions in `man grep`, under *REGULAR EXPRESSIONS*. 

## Solution: the Bash parser

When the separators are whitespace (one or more), we have a really nice solution
using Bash's own parser, the one used to split arguments on the command line!

You can do this with the command `set -- $line`, which will set the positional parameters `$1`, `$2`, etc.
You can confirm this with `help set`: 

> Set or unset values of shell options *and positional parameters*.

To be more precise, I'm using `set -- $line` (with `--`), which avoids problems when `$line` 
contains words starting with `-`. As with many other commands, `--` means we have finished with options (the ones
starting with `-` or `--`) and what is left is only the arguments.

For your convenience, let's repeat the input file `lvs.txt` (this was obtained on one of my systems with a simple `lvs > lvs.txt`):

```
 LV               VG  Attr       LSize    Pool Origin Data%  Meta%  Move Log Cpy%Sync Convert
  base-100-disk-0  pve Vri---tz-k    8.00g data                                               
  base-101-disk-0  pve Vri---tz-k    4.00m data                                               
  base-101-disk-1  pve Vri---tz-k    8.00g data                                               
  data             pve twi-aotz-- <167.06g             11.02  1.32                            
  root             pve -wi-ao----   50.00g                                                    
  swap             pve -wi-ao----    1.00g                                                    
  vm-101-cloudinit pve Vwi-a-tz--    4.00m data        9.38                                   
  vm-102-disk-0    pve Vwi-aotz--   20.00g data        52.44                                  
  vm-103-disk-0    pve Vwi-aotz--  100.00g data        3.99                        
```

Now the script using `set -- $line`:

```
cat lvs.txt | while read line
do
  set -- $line
  LV=$1      # I'm defining variables with the
  VG=$2      # same name as columns in output!
  Lsize=$4
  echo "$LV $VG $Lsize"

  # do some other smart stuff with the information
done
```

The output will be as expected:

```
LV VG LSize
base-100-disk-0 pve 8.00g
base-101-disk-0 pve 4.00m
base-101-disk-1 pve 8.00g
data pve <167.06g
root pve 50.00g
swap pve 1.00g
vm-101-cloudinit pve 4.00m
vm-102-disk-0 pve 20.00g
vm-103-disk-0 pve 100.00g
```

If your shell script is using command-line arguments, you must save them before using `set`.

At first, it seems you could use the same `set -- $line` even when the separator is 
not whitespace, by setting Bash's internal variable `IFS` (Internal Field Separator). 
Unfortunately, in this case consecutive delimiters 
are NOT collapsed into one, so it isn't much fun.

---

[Back to Table of Contents](05-TOC.md)
