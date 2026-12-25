# Useful external commands

The whole shell syntax won't be very useful without external commands.
Here is a partial list of what I think
are the most useful external commands in shell scripting.

Many of them are for text manipulation, since the Unix mantra is "everything is a (text) file".
You can convert any command output to a text file using redirects.
Or you can use some commands as *filters*, reading STDIN and writing to STDOUT, using pipes.
Or you can use Bash *command substitution* to assign the command output to a variable
(for example `h=$( hostname -f )`).

Commands for copying or moving files will usually have the form:
```
cp|mv|rsync|scp [options] SOURCE  DESTINATION
                               --->
```

On Debian-based systems, you can find a list of such basic commands by running
`dpkg -L coreutils | grep bin`
and then use `man` on each of them to see the usage and options.

## Cat

Everyone knows `cat file` will show a file on the terminal. But why this name?
What does it have to do with cats?

The name comes from *conCATenate*, and it means this command concatenates files.
How exactly? Well, `cat` sends the files to STDOUT,
and then with a simple redirect you concatenate them:
`cat file1 file2 >file_result`.

## Head and tail

These will print the first (`head`) or the last (`tail`) lines in a file.
By default 10 lines, but that can be changed with `-n number`.
You can also use `-n` with a negative number.

Although not often used in shell scripting, it's worth remembering:
with option `-f`, `tail` will *follow* the changes in a file (or even multiple files).

```
tail -f /var/log/apache/access.log
tail -f /var/log/messages | grep firewall
```

## Grep

`grep` is a command which reads a file (or more) and shows only lines matching a pattern.
Its syntax looks like:

> `grep [OPTION...] PATTERN [FILE...]`.

It can be used as a filter:
```
# run the command and show only lines containing the string
ps -ef | grep nginx
```

The pattern can be a simple string or a *regular expression*, where some special characters
have special meaning.

Some frequently used options:
- `-i` — ignore case (case-insensitive pattern matching)
- `-v` — invert match (show lines NOT containing the pattern)
- `-c` — count (instead of showing lines, shows a count of lines matching the pattern)
- `-q` — quiet (do not show matching lines, just set the exit status if there is a match)

As always, `man grep` is your friend, including an explanation for *REGULAR EXPRESSIONS*.

## Sed

`sed` is the *stream editor*, applying programmatic transformations to text. This one is very complex,
so I will just show a simple example to do a *search and replace* over a text file:
```
cat some_text_file.txt | sed 's/linux/Linux/' >result.txt
```

As a side note, there is a joke named **the useless use of cat award**. Like many other commands,
`sed` will read a file passed as an argument, so you can avoid `cat` and simplify to:
```
sed 's/linux/Linux/' some_text_file.txt >result.txt
```
In my opinion, using the first variant is not such a huge mistake, just a source of fun.

## Awk

I won't even touch this: it is a programming language in itself, with complexity somewhere between
shell scripting and Perl. It's a pattern-scanning and text-processing language;
by default it reads STDIN line by line, and it has regular expression matching,
variables, string and number processing, `if`s, `while`s, etc.

In some shell scripts you will see trivial `awk` usage, like `ps -ef | grep bash | awk '{ print $2 }'`,
which will just print some PIDs. There are easier ways to do that; see the chapter
on *[Splitting lines](40-splitting-lines.md)*.

If you need `awk` in your shell scripts, consider learning it and using it standalone ;-)

## Find

`find` is a command to find files matching various conditions in a directory hierarchy. It sometimes has a strange syntax, but basically it is:

> `find [options] [starting-dir] [expression]`

See an example usage in chapter [The magic of *while read line* loop](30-the-magic-while-read-line-loop.md).

## Tr

Translate (or delete) characters. You may do that with `sed`, but for some cases `tr` is simpler.

```
# convert small letters to capitals
echo "LiNuX" | tr 'a-z' 'A-Z'
```

## Cut

You can define a *delimiter* and select only some fields to be printed.
See it in action in the chapter *[Splitting lines](40-splitting-lines.md)*.

## Sort and uniq

`sort` will sort lines of text files. See `-k`, `-n`, and other options.
Option `-u` is for *unique*, though it was probably missing in older versions.
You can also use the dedicated `uniq`, which omits adjacent repeated lines (which is why it's usually paired with `sort`).

## Wc, Nl

- `wc` — word count (it counts lines with `wc -l`).
- `nl` — add line numbering to a file.

## Jq and Yq

These are modern tools for processing JSON files (`jq`) and YAML files (`yq`).

## Files

- `touch` — create an empty file or change file timestamps
- basic file manipulation: `cp`, `mv`, `chmod`/`chown`/`chgrp`, `ln`
- delete a file — `rm`
- `mktemp` — create a temporary file

## Directories

- create a directory — `mkdir`
- delete an empty directory — `rmdir`
- delete a non-empty directory — `rm -rf`

---

[Back to Table of Contents](05-TOC.md)
