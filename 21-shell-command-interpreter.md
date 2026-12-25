# The shell as a command interpreter

Even if I recommend reading other books for an introduction to the shell and to shell scripting,
I'll try my best here.

The shell is first and foremost a *command interpreter* and only secondarily a programming language.

As a command interpreter, you have the familiar (text) terminal, and
in an infinite loop the shell executes commands:
- print a prompt
- wait for the user to type a command, finished with ENTER
- interpret the command: if it is a *built-in*, execute it; if it is not a built-in command,
try to run it as an external command (the `fork` and `exec` system calls), searching for it in `$PATH`
- wait for the command to finish (the `wait` system call)
- start the loop again by printing the prompt

When executing a command, the shell will do some spectacular things:
- *File globbing*: for example, running `ls book.*`, the shell expands the
`*` to match all files starting with `book.` and passes those as arguments to the command `ls`.
Note that it is the shell that does this expansion, and the command itself will not see the argument `book.*`,
but something like `book.md book.txt` or whatever files result from the glob expansion.
- If you do not give files as arguments to a command, the command will try to read data from STDIN
(standard input).
- The output of a command is usually to the terminal (STDOUT — standard output),
but it can be redirected to files with `>` (overwrite the file) or `>>` (append to the file).
For example: `ls book.* >file-list`.
- There is also a dedicated channel for errors, STDERR, and it can be redirected separately from STDOUT using
file descriptor 2 (because 0 is STDIN, 1 is STDOUT, and 2 is STDERR), for example:
`ls book.* >file-list 2>errors.txt`.
- Because most commands read from STDIN and write to STDOUT, two (or more) commands can be
connected using a *pipe*. For example, running `ls -1 book.* | wc -l` will take the output of the first
command and send it to the input of the second command, which counts lines, thus giving the number of
files matching `book.*`.
- Commands also have an *exit status* or *exit code* set in the special variable `$?`. This is an
integer between 0 and 255, with 0 meaning that the command finished correctly and is considered *true* in
conditional expressions, as we will see later. Any other number different from 0 can be used by the command
itself to signal various errors, and it is considered *false* in conditional expressions.

Because pipes and redirects are so important, I will give some more examples.

## Pipes

The `|` symbol placed between two commands means that we run the first command and send its output to the second command.

A classic example:
```
# try one by one those commands:
cat /proc/cpuinfo
cat /proc/cpuinfo | grep processor
cat /proc/cpuinfo | grep processor | wc -l
```

This example also shows us how to read such commands when we see them for the first time:
simply break them down, left to right,
and think about what the output is at each step and how it's transformed by the next command.

(As a side note, there is a single command, `nproc`, that does basically the same thing.)

## Redirects

Closely related to pipes, and actually older, are redirects.
In Unix/Linux, every program has 3 file descriptors attached by default:
STDIN (standard input), STDOUT (standard output), and STDERR (standard error).
By default, STDIN is the keyboard, and STDOUT and STDERR are the terminal, but all of them can be redirected:
```
$ ./some_shell_script    # runs, reads data from the keyboard and writes to the terminal
$ ./some_shell_script <input_file.txt # runs but reads data from a file
$ ./some_shell_script >output.txt     # runs and writes data (overwrite) to a file
$ ./some_shell_script >>output.txt    # runs and writes data (append) to a file

$ ./some_shell_script  2>err.txt        # runs and sends the errors to a dedicated file
```
Of course, all of these can be combined.

Some virtual files are commonly used with redirects:
```
$ ./some_shell_script 2>/dev/null   # throw away stderr
$ dd if=/dev/zero of= [...]         # read from /dev/zero - a virtual file with infinite zeros

# generate a random password
# dd reads the virtual file /dev/random
# pipe through base64 to convert to printable characters
# the redirect writes the result to the file password.txt
$ dd status=none if=/dev/random bs=1 count=12 | base64 >password.txt
```

The difference between `>` and `>>` is that the first will create a new file or overwrite an existing one,
while the second will append to an existing file or create a new one.
Pay special caution when using `>` since there is no warning when
overwriting and potentially destroying an existing file.
There is a setting to avoid that, `set -o noclobber`.

Now since I hope you have a better understanding of redirects and pipes, try this exercise:
emulate the pipe symbol without using it. Assume you want to replicate the result of two simple commands like
`grep pattern file.txt | wc -l` but you are not allowed to use the pipe symbol.

A pretty simple solution, given the context, right? Just run the first command with output redirected to a temporary file,
then run the second command reading that file, then delete the temporary file:

```
grep pattern file.txt > /tmp/tmp_file
wc -l < /tmp/tmp_file
rm /tmp/tmp_file
```

In the second line, the symbol `<` is redundant
since `wc` accepts a file as an argument. Many commands do, and that's why
the symbol `<` is less common in practice. In the first line, `grep pattern file.txt` is the same as `grep pattern <file.txt`.

There is one very special case in which this will fail — do you know it?
If the filesystem is full (or read-only), the redirect
`grep pattern file.txt > /tmp/tmp_file` will fail.
But the pipes will work since those are using a kernel buffer (in memory)!

---

[Back to Table of Contents](05-TOC.md)
