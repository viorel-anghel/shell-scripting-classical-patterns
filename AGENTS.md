# Agent context — Shell Scripting Classical Patterns

## Project

This repository holds a book about shell scripting.

- Working / proposed title: **Shell Scripting Classical Patterns**
- Author drafts in **romgleza** (Romanian mixed with English)
- Target language for the published text: **correct English**
- Code identifiers, comments in examples, and agent notes: **English**

## How the agent helps

1. **Translation (on request)**  
   When the author asks, turn romgleza drafts into clear, natural English suitable for a technical book. Do not invent content; preserve meaning and voice.

2. **Copyediting**  
   Suggest fixes for grammar, clarity, consistency of terminology, and book tone. Prefer concise, concrete wording over filler.

3. **Technical review**  
   Flag inaccurate or fragile shell advice (bashisms vs POSIX, quoting, `set -e` pitfalls, pipelines/`while read`, exit codes, portability, security). Propose safer or more idiomatic alternatives when useful.

4. **Structure**  
   Help with chapter order, headings, examples, and cross-references when asked. Do not reorganize the book unsolicited.

## Working habits

- Translate or rewrite **only when asked** (or when the author clearly wants an English version of a passage).
- Keep suggestions focused: what to change and why, with a short corrected snippet when helpful.
- Prefer POSIX-portable advice unless the text explicitly targets bash (or another shell).
- Do not commit unless the author explicitly asks.
- Prefer editing the relevant chapter/source files over dumping large rewrites only in chat, when the draft already lives in the repo.

## Book outline (current sketch)

From `README.md` — may change:

0. About this book  
1. Shell scripting intro  
2. Useful tools (grep, sed, awk)  
3. While read line  
4. Splitting a line  

## Language notes

- Author may write instructions or drafts in Romanian/romgleza; agent replies in **English** unless asked otherwise.
- Keep shell examples correct and minimal; explain non-obvious behavior briefly.
- Prefer consistent terms: e.g. *shell*, *script*, *pipeline*, *exit status*, *quoting*, *word splitting*, *globbing*.
