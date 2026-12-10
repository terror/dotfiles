---
name: write-post
description: How to draft, rewrite, shorten, audit, and publish blog posts for liam.rs (posts/*.md) in the author's plain voice. Use this whenever the user asks for a new post, a pass on an existing post, a style or accuracy audit, a publish/no-publish call, or says a draft sounds like an LLM, is cringe, is too long, or needs more personality. Also use it for other prose the user will publish under their own name, such as a README introduction or a release announcement.
---

# Writing posts for liam.rs

The author publishes under their own name to technical readers who check claims
and notice machine-sounding prose. Two drafts of one post were rejected before
a third was accepted, and the reasons were always the same: the draft sounded
machine-written, tried to be clever, or ran long. This skill records what the
accepted version did differently, so the first draft of the next post can
start there.

## The voice

Write the way the author's own early posts read: first person, plain words,
one thing after another. Read `posts/from-bash-to-vim-and-back.md` and
`posts/how-i-read-blogs.md` before drafting. A sentence from them: "I use
Neovim alot, and sometimes I quit the editor to run some arbitrary Bash
command." That is the register. It says what the author does and why, with no
performance.

Well-received posts about personal setups are written the same way. They open
with what happened and what the post contains, they use literal headings, they
show real config, they state tradeoffs flatly, and they stop when the content
stops. `references/research.md` has example posts, the tells that make readers
call a post machine-written, and pairs of bad and plain sentences. Read it
before a first draft or a style audit.

"More personality" does not mean jokes. The author asked for more personality,
got a draft with quips in it, and called it cringe. Personality here comes from
specifics and from plain opinions with a reason attached: "I kept Homebrew
because all of these packages were already installed with it."

## Rules that came out of the rejected drafts

Each rule has the sentence that was rejected and the one that replaced it.

**Open with the fact, then say what the post covers.** No scene, no hook, no
teaser.
- Rejected: "A few days ago I ran `brew install wasmtime` and told nobody."
- Accepted: "I use nix-darwin to configure my Mac."

**Titles and headings are labels.** The author turned down "Nix for settings,
Homebrew for packages" and "Keeping Homebrew honest" and chose "How I configure
macOS with Nix". Existing titles: "Useful git aliases", "How I read blogs",
"From bash to vim and back". Headings name what the section holds ("macOS
settings", "Unlisted packages", "Downsides"), and a short post needs few of
them.
- Rejected: "Ten minutes of \"uninstall\"", "Two things nix-darwin had opinions
  about"

**No quips, zingers, or punch lines.** If a sentence exists to land, cut it or
turn it into the fact it was dressing up.
- Rejected: "It has never heard of a Nix parser."
- Accepted: "The scripts edit the file as text and don't parse Nix."
- Rejected: "So far that's been worth 1.6 GiB."

**Tools do things. They don't want, know, refuse, or have opinions.**
- Rejected: "nix-darwin wants to manage the Nix installation, and so does
  Determinate Nix."
- Accepted: "nix-darwin and Determinate Nix both manage the Nix installation,
  and nix-darwin gives an error if both are enabled."

**No aphorisms, morals, or tidy closers.** End on a link or the last fact.
- Rejected: "A check that nags needs a cheap way to obey it."
- Rejected: "...which is the argument for the check."
- Accepted ending: "Everything is in my dotfiles, and `docs/setup.md` has the
  steps for a new machine."

**No setup-then-reveal.** Say the thing in the first clause.
- Rejected: "That refusal is most of the reason Nix is on this machine."
- Rejected: "The name misleads: Nix stays on, and nix-darwin stops managing it."
- Accepted: "I set `nix.enable = false`, which turns off nix-darwin's side."

**No rhetorical questions as transitions**, no "one limit:" style openers, no
lists of three built for rhythm, no em dashes, no "it's not X, it's Y".

**Join sentences the way a person talking would.** A run of short declaratives
reads as edited-to-be-plain, which is its own tell. The author's older posts
hang clauses off sentences with "and", "so", and "which".

**Explain a command by breaking it down in a list**, as the author's bash post
does ("To break the command down a bit:"). Define each tool or term in a clause
the first time it appears, for a reader who has never used it.

**Say the downsides plainly and answer the obvious objection** in the post. For
the Nix post that was "a Brewfile and a shell script could do most of this",
and the post says so itself.

**Keep it short.** The accepted Nix post is about 830 words with six headings
and no diagram. Paragraphs stay under about 65 words. Cut any section that is
off the argument, even if it is true and took work to verify.

**Diagrams only when asked.** The deep-dive post on `just-lsp` was asked to
have SVG diagrams and has five. The short setup post got one unprompted and the
author didn't want it. If a diagram is requested, see "Site mechanics" below.

**Don't promise a structure the post doesn't keep.** An earlier post said it
"follows one edit" through a system and then wandered off; the author noticed.

## Facts

Readers check. Every claim goes in only after it has been verified against the
source, the git history, or a local run.

- Read the code or config the post describes before writing about it, and read
  the git log for the story (dates, what was tried and replaced).
- Run the tools. Capture real output for every block that shows output, and
  say "trimmed" when it is trimmed.
- Excerpts must match their source line for line. Mark every omission with the
  language's comment and `...`, including omissions at the start of a block
  and between blocks.
- Count things with a script and recount after edits. One draft said 147
  formulae because a count of quoted strings missed an entry written as an
  attribute set.
- Check relative dates against commit dates ("two weeks ago" was six days for
  half of what it described).
- Write first-person statements only from evidence. The author's motives,
  feelings, and habits are not in the repository. When a sentence needs one,
  leave it out, or write it and list it in the report as an inference for the
  author to confirm or cut.

## Process

1. Research: the source material, the two reference posts for voice, and
   `references/research.md`. For an unfamiliar topic, send subagents to primary
   sources (docs, changelogs, source code) and ask for URLs with every claim.
2. Draft plainly. Aim short.
3. Run the `scripts/lint.py` in this skill's directory on the post
   (`python3 <skill directory>/scripts/lint.py posts/<file>.md`) for word count,
   long paragraphs, long lines, and common tells.
4. Audit with independent subagents on a snapshot copy of the draft, each with
   one lens and a word limit:
   - a fact check against local sources, restricted to read-only commands (list
     the allowed ones; one checker ran `mise exec` and it pruned an installed
     tool version);
   - a plain-style reader who is told the draft was rejected as LLM-sounding
     and is given the tells list;
   - a cold reader who has never used the tool the post is about.
   Don't hand a reviewer your conclusion, and tell style reviewers not to
   suggest jokes, metaphors, or a concluding thought.
5. Apply the findings, rerun the lint, and check the post renders:
   `pandoc -f markdown -t html posts/<file>.md > /dev/null`.
6. Report: what was verified and how, what the reviewers found, every inferred
   first-person claim, and anything only the author can supply.

The author often has `cargo run serve` running and reads drafts in the browser
as they change, so write the file early and expect feedback mid-task.

## Site mechanics

- Posts are `posts/<slug>.md` with `title` and `date` frontmatter. The slug
  comes from the title, so a rename changes the URL.
- Wrap prose at 80 columns without breaking inline code spans or links.
- External links take `{target="_blank"}`.
- Raw HTML goes in a fenced block marked `{=html}`.
- For a requested diagram, use inline SVG styled with the site's CSS variables
  (`--black`, `--light-black`, `--dark-white`, `--cyan`) so it works in light
  and dark mode. `posts/inside-the-just-language-server.md` has the style block
  and five examples. Render it to PNG with `rsvg-convert` to look at it.
- Don't stage or commit unless asked. To publish: set the date to the day it
  goes out, run `cargo run generate` and then `just web-format`, commit only
  the post, its generated page, the index pages, and the feed, and title the
  commit and PR like earlier ones: `Add '<Post title>' post`.
- `just typos` rewrites intentional misspellings in posts; don't run it over a
  post that has them.
