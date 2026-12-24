# The shell as a programming language

The shell can also be used as a programming language,
by writing shell commands in a file and then running that file
through the shell.

As in any (procedural) programming language, we'll have:
- variables
- sequential operations
- conditional instructions
- loops
- functions (or procedures)

Besides redirects and pipelines (see previous chapter),
the shell also has some special constructs like:
- command substitution
- arithmetic expansion
- environment variables
- positional and special parameters

Below is a quick review of all those things.

## Variables

In shell scripting you define a simple variable with something like `x=1` or `a="abc"`, and you read its content using the sign `$`:
```
a="abc"

echo a     # this will write the string "a"
echo $a    # this will write the content of the variable a
```

Please note that no space is allowed between the variable name and the sign `=`, or you will get this error:
```
a = 1
-bash: a: command not found
```

which shows one important thing: the shell treats one or more spaces as a separator between commands and arguments.
`a = 1` means execute command `a` with arguments `=`, `1`. This is where the shell differs from other programming languages: if it encounters a word that is not a built-in command, it will try to use it
as an external command, searching for it in `$PATH`.

Modern `bash` also has arrays and associative arrays (hash maps or *dictionaries* in Python).
I prefer not to use those (!?) and I will discuss this later.

## Command substitution

In this example there is a special assignment in shell scripting, named *command substitution*:
`a=$( date )`. The shell runs the command `date` and the output is assigned to the variable.

Many years ago, backticks were used for this technique, like this: ``a=`date` ``. Fortunately,
this syntax, which was extremely hard to read, has been abandoned.

## Arithmetic expansion

The shell has integer arithmetic, for example: `a=$(( 1 + 2 ))`.

In general this is enough, but if you really need floating point, you can use `bc`,
which is a command-line calculator in which you can specify the number of decimals with `scale`:
```
$ a=1
$ b=2
$ echo $(( $a / $b ))  # integer arithmetic
0

$ echo "scale=2; $a / $b " | bc  # scale=2 -> exactly 2 decimal places
.50
```

## Sequential operations

There is nothing special here.
You write commands one on a line or, if you want, on the same line separated with `;`.
You do that usually on the command line.

Other separators between commands like `&&` and `||` are in fact special conditionals,
discussed below.

## Conditionals

Before discussing shell conditionals, you need to understand a special shell behavior:
any command you run will set a so-called *exit status* (or *exit code*).
If the command runs successfully, the exit code is 0
and a condition based on it will be interpreted as true.
Other numbers as exit codes (1-255) may signal various errors and are interpreted as false in conditionals.
Normally you find those codes by running `man command` and looking at the section
`Exit status:` or similar. A quick example:
```
$ ls /abc
ls: cannot access '/abc': No such file or directory
$ echo $?  # this special variable shows the exit code of the last command
2
```

In shell scripting the conditionals are based on exit codes. In other words,
you don't have something like `if (condition) then ...` but something like `if command; then ...`, which means
"run command and if true (exit code = 0) then ...". A quick code snippet just to show you the full syntax:
```
if cd $DATA
then
  echo ok in data directory
else
  echo "failed to cd into data directory $DATA"
  exit 1
fi
```

To use *normal* conditions like in other programming languages, you use `test`, or as it is usually known, `[`.
`test` is an external command; try `man test`. With `test` you have:
- integer equality (`-eq`), greater than (`-gt`), greater or equal (`-ge`), etc.
- string equality (`=`), length is zero (`-z`) or nonzero (`-n`)
- boolean expressions using `!` for not, `-a` for and, `-o` for or
- file existence, newer than, size, etc.
To see all options, read `man test`.

Bash also has an internal test command, using `[[ ... ]]`. For more details on this, try `help [[`
(`help` is an internal command providing help on internal commands ;-)) or `man bash`.

A classic mistake is to create programs named `test`. In this case, depending on `$PATH` order, you may run
the `test` as in `[` instead of your program. It is useful to check with `which` what exactly you run:
```
$ which test
/usr/bin/test

$ which [
/usr/bin/[

$ which [[
# no output since which doesn't consider bash internal commands
# man which -> locate a program file in the user's path
```

### Shortcut conditionals

You can chain commands using logical operators `&&` (and) and `||` (or), for example:
```
cd $DATADIR || exit 1    # tries to cd and exits if it fails

apt update && apt upgrade -y  # I'm sure you've seen this before

[ "$var" ] || var=1   # set the variable if undefined
```

## Loops

Without loops, i.e., repetitive actions, programming languages would be almost useless.
In shell scripting there are two main ways to do this: `for` and `while`
(also `until`, but you will not need it).

A `for` loop looks like this: `for NAME in WORDS ... ; do COMMANDS; done`, for example:

```
for i in staging dev prod
do
   echo "Environment $i"
   # do something
   # variable $i will have the value staging, dev, prod
   # on each iteration
done
```

A notable thing here is the `seq` command, which prints a sequence of numbers; try this:
```
for i in $(seq 1 5)
do
  echo $i
  # maybe do something on "server$i" ;-)
done
```
Note the command substitution above.

The `while` loop syntax is `while COMMANDS; do COMMANDS-2; done`, for example, emulating the `for` loop above:
```
i=1
while [ $i -le 5 ]
do
  echo $i
  i=$(( $i + 1 ))
done
```
Note the `test` (`[`) and the arithmetic expansion above.

In the next chapter I'll discuss more interesting `while` loops.

You may create an infinite loop with:
```
while :
do
   # something
done
```
where `:` is an internal Bash command doing nothing and always returning true.

There are two special keywords which may be used in all loops:
- `break` — exit from within a `for`, `while`, or `until` loop
- `continue` — resume the next iteration of the enclosing `for`, `while`, or `until` loop
Those are usually combined with conditionals, and you will see them in action in the next chapters.

### When to *for* and when to *while*

Use `for` when the items are available upfront as a list, glob, or arguments.

Use `while` when repetition depends on a condition, command success, 
or reaching EOF while reading a stream.

Sometimes, when you pass too many arguments to an external command (such as `for i in $(ls *.png)`), 
you may encounter the error `Argument list too long`,
because the kernel limits the total size of arguments + environment 
(ARG_MAX, typically 1–2 MiB depending on the OS). 

## Functions

The shell also has functions (or procedures with a return code); they can be defined
with `function name { COMMANDS ; }`. When invoked, arguments are passed to the function as
`$1`, `$2`, etc., exactly the same as to a script.

A quick example:
```
# defining the function
function backup_one_server() {
  server_name=$1  # get the first argument
  echo "starting backup for $server_name"
  # ...
}

# calling the function
for i in server1 server2 server3
do
  backup_one_server $i
done
```

Functions are useful in shell scripting, but you must be careful to avoid unnecessary complexity.
If your script becomes too *heavy*, many pages full of functions, maybe you should consider
a *real* scripting language, like Python.

## Environment variables

Environment variables are defined outside the script and can be used in it. Some of them
are defaults, some others are defined in system or user configuration files, and some can even be defined by you,
outside the script.

Some quick examples:

```
$ echo $PATH   # you didn't define this, but still it has a value
$ PATH="$PATH:$HOME/bin" # you may even redefine it if you need

$ export A=1 # define and export an environment variable
$ ./my_shell_script # run a script; variable A will have the defined value

$ A=1 ./my_shell_script # same thing, single line
```

## Positional and special parameters

Things like `$1`, `$2`, etc. are called *positional parameters* and are assigned
from the shell's arguments when it is invoked. For example:
```
$ cat my_shell_script
echo $1
echo $2

$ bash my_shell_script one two
one
two
```

`$#` will give the number of positional parameters in decimal.
But you can process all of them, no matter how many, with a simple
`for i in $* ...`.

You can read more in `man bash`, under *Special Parameters*.
