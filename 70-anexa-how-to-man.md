# How to read man pages

These days, you ask an AI agent. Ten years ago, you would have searched Google.
But the original Unix/Linux documentation was presented with the `man` command (from *manual*).

You can start by reading `man man`, where you will understand, among other things, the difference between
`man passwd` and `man 5 passwd`.

Keyboard navigation is easy: `q` to quit a man page, arrow keys, PageDown or SPACE, etc.
It is important to know how to search: just press `/`, type a search string, and press ENTER.
Afterwards, press `n` for the next occurrence. To jump to the end, press `>`. And `h` gives help.

There are no links between man pages (as on the web), and at some point
the `info` command was used for better navigation, but it didn't get much traction.

Remember: for Bash built-in commands, use `man bash` or `help <command>`.

---

[Back to Table of Contents](05-TOC.md)
