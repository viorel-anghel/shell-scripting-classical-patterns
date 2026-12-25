# About this book

This book is written by Viorel Anghel a.k.a. Vang, after about 30 years of careful planning ;-) Seriously, I should have written this one about 30 years ago, after I had learned a bit of Linux and shell scripting. But I never had the time, the inspiration, etc.

Why now? I have 2 weeks free at the end of December 2026 and, somehow inspired by Mo Gawdat, I have decided it's finally time. I realize the book is going to be read by a few friends and mostly by AI agents, but still, I hope this is going to be helpful for someone.
Also, it's going to be totally free, as a gift to you, my dear reader.

There are other books on shell scripting, and I'm not going to repeat them by providing an exhaustive guide to this topic. Instead, I'll assume you already know a little bit, and I will discuss important and specific shell scripting techniques and my opinions.

For example, I recommend at least browsing these free, open-source books from The Linux Documentation Project (tldp.org):

- [Bash Guide for Beginners](https://tldp.org/LDP/Bash-Beginners-Guide/html/Bash-Beginners-Guide.html)
- [BASH Programming - Introduction HOW-TO](https://tldp.org/HOWTO/Bash-Prog-Intro-HOWTO.html)
- [Advanced Bash-Scripting Guide](https://tldp.org/LDP/abs/html/)

Some random notes for which I couldn't find a better place:

- If you already know some shell scripting, jump straight to the chapter
[**The magic of *while read line* loop**](30-the-magic-while-read-line-loop.md). That's where the magic is ;-)
- Even if I don't always specify it, I'm talking about the Bash shell, `/bin/bash`. Some examples might not work with `/bin/sh`, which is a simpler shell.
- I know about the pedantic style suggested by [ShellCheck](https://www.shellcheck.net), and I choose when to use it and when not to. Do not send me complaints when I write `$var` instead of `"$var"` or even `"${var}"` — it's just plain ugly ;-)

I'm not using some modern Bash constructs, for various reasons:

- Arrays — usually you don't need them; see the chapter [**The magic of *while read line* loop**](30-the-magic-while-read-line-loop.md).
- Associative arrays — I recommend you try a *standard* programming language instead, like Python (Perl, anyone?)
- Pattern matching — I'm fine with `grep` and `sed`, thank you. If you want to explore this, see `man bash`, *Pattern Matching*.
- `[[ ... ]]` — the shell's internal expression evaluator. I'm fine with the old (external) `test` (also known as `[ ... ]`). If you need this, see `man bash`, *CONDITIONAL EXPRESSIONS*.

## Whoami

Viorel Anghel a.k.a. Vang, professional Linux system administrator for many years, then converted to DevOps, cloud engineering, and whatever other names are popular nowadays. One of the first members of the [Romanian Linux Users Group](https://www.lug.ro). Certified in Red Hat, AWS, and Kubernetes (all expired, of course). Lately, I've been leading, mentoring, and working with a team of DevOps engineers at [eSolutions.tech](https://esolutions.tech).

## AI notice

I used AI to help with the English language and copyedits.
To be honest, in some cases it also spotted some technical errors.

I don't really know which model it was, and I don't think that matters here.
Any errors that remain are mine.


---

[Back to Table of Contents](05-TOC.md)
