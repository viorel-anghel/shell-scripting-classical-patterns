# Useful external commands

The whole shell syntax won't be very useful without external commands.
Here is a partial list, what I think 
to be the most useful external commands in shell scripting.

Many of them are for text manipulation since the Unix mantra is "everything is a (text) file".
You can convert any command output to a text file using redirects. 
Or you can use some cammands as *filters*, reading STDIN and writing to STDOUT, using pipes.
Or you can use bash *command substitution* to assingn the command output to a variable
(for example `h=$( hostname -f` ).

On a Debian based systems you can find a list of such basic commands by running
`dpkg -L coreutils | grep bin`
 and then use `man` on each of them to see the usage and options.

## Cat
Everyone knows `cat file` will show a file on terminal. But why is this name? 
What it has to do with cats?

The name comes from *conCATenate* and it means this command concatenate files. 
How exactly? Well, `cat` is sending the files to STDOUT, 
then with a simple redirect you concatenate them: 
`cat file1 file2 >file_result`. 

## Head and tail
TBD

## Grep

Grep is command which reads a file (or more) and shows only lines matching a pattern. 
It's syntax looks like: `grep [OPTION...] PATTERN [FILE...]`. 

It can be used as a filter:
```
# run the command and show only lines containing the string
ps -ef | grep nginx
```

The pattern can be a simple string or a *regular expression* where some special characters
will have special meaning.

Some frequently used options:
- -i ignore case (case insensitive pattern matching)
- -v invert match (show lines NOT containing the pattern)
- -c count (instead of showing lines, shows a count of lines matching the pattern)
- -q quiet do not show lines matching, just set the exit status if there is a match

As always, `man grep` is your friend, including an explanation for *REGULAR EXPRESSIONS*.

## Sed
Sed is the *stream editor*, applying programatic transformations to text. This one is very complex
so i will just show a simple example to do a *search and replace* over a text file:
```
cat some_text_file.txt | sed 's/linux/Linux/' >result.txt
```

As a side note, there is a joke named **the useles use of cat award**. Like many other commands,
sed will read a file passed as argument so you can avoid the `cat` and simplify to:
```
sed 's/linux/Linux/' some_text_file.txt >result.txt
```
In my oppinion, if you use the first variant is not such a big mistake, just a source for fun. 

## Awk
I won't even touch this, it is a programming language in itself, as complexity somwhere between 
shell scripting and Perl. It's a pattern scanning and text processing language, it has
variables, regular expressions, `if`s, `while`s, etc.

In many shell scripts you will see trivial awk usage, like `awk { print $1 }' which will
just print the first argument. 

## Find
TBD

## Tr
TBD

## Cut
TBD

## Sort and unique
TBD

## Basename and dirname
TBD

## Wc, Nl and Sum
TBD

## Files
- touch - create an empty file or change file timestamps
- basic file manipulation: cp, mv, chmod/chown/chgrp, ln 
- delete a file - rm
- mktemp - create a temporary file

## Directories
- create a directory mkdir
- delete and empty directory - rmdir
- delete a non-empty directory - `rm -rf`

