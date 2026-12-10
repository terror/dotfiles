# Style notes for the write-post skill

Collected 2026-12-09. Re-fetch a page before quoting it.

## Contents

- Posts to read for register
- What those posts have in common
- Objections readers raise
- Tells that make text read as machine-written
- Plain-style authors and their mechanics
- Writing guides
- Bad and plain pairs

## Posts to read for register

Well-received posts about personal setups and dotfiles:

- [macOS Nix setup: an alternative to Homebrew](https://wickedchicken.github.io/post/macos-nix-setup/).
  First: "I recently got a new Macbook, and began setting up the Nix package
  manager to install my developer toolset." Last: "Good luck and have fun with
  Nix!" Headings are questions and tasks ("Why not Homebrew?", "Installing
  Nix"). Opinions come with a concession: "If Homebrew works for you, then by
  all means keep using Homebrew!"
- [macOS Setup after 15 Years of Linux](https://hookrace.net/blog/macos-setup/).
  First: "About 3 years ago I wrote about my Linux Desktop Setup and having
  used pretty much the same software setup for 10-15 years." Headings are
  one-word labels ("Terminal", "Mouse"). Problems stated flat: "Unfortunately
  the mouse scrolling seems to have an acceleration, which I have not been able
  to disable yet."
- [A decade of dotfiles](https://evanhahn.com/a-decade-of-dotfiles/). First:
  "My first commit to my dotfiles repository was ten years ago. Here are a few
  things I've learned about maintaining a system configuration in that time."
  Tradeoffs scoped to the author: "(For me, anyway!)"
- [Dotfiles Management](https://mitxela.com/projects/dotfiles_management).
  First: "Not much of a project, but this might be useful for some folks.
  Here's how I am currently keeping track of all the configuration for my
  laptop." Code introduced with "We make an alias:".
- [Migrating from GNU Stow to Chezmoi](https://rednafi.com/misc/chezmoi/).
  Last: "Everything here lives in my dotfiles repo. Steal whatever looks
  useful." Opinions carry their reason: "Upgrades stay manual since I want to
  see what's about to change first."
- [Using Nix on macOS](https://checkoway.net/musings/nix/). First: "I recently
  started using the Nix Package Manager on macOS and the process has been
  painful." Blunt: "Nix is an extremely complex system that is poorly
  documented."

A counter-example:
[Going immutable on macOS, using Nix-Darwin](https://carette.xyz/posts/going_immutable_macos/).
It has slogan headings ("The learning curve cliff"), flourishes ("Period.",
"the secret sauce"), and a closing moral ("there is a profound peace of mind in
knowing that your system is defined by code"). Readers argued with its tone
more than they used its content.

## What those posts have in common

- Median sentence length of 15 to 24 words, declarative, few stacked clauses.
- First person. Past tense for what happened, present for how it works now.
- Vocabulary is tool names, paths, and commands. Evaluations are small words:
  "fine", "works", "painful", "nice", "unfortunately".
- A hedge appears once, where knowledge actually ends ("I haven't figured out
  yet").
- They open with what happened and what the post contains, and end on a link,
  a sign-off, or one recommendation.
- Titles and headings name the contents.

## Objections readers raise

Answer these in the post, in a sentence or two, before a reader has to ask.

- How does this compare to the simplest alternative? For a Nix and Homebrew
  post that is a Brewfile and a small setup script.
- Does it survive an operating system update?
- Who shouldn't bother?

Readers praise posts that are honest about why the author tried something and
that describe what living with it is like.

## Tells that make text read as machine-written

1. "It's not X, it's Y."
2. Saying what something is not right after saying what it is.
3. Em dashes in volume.
4. Lists of three after a colon.
5. Staccato drama: "That's the exploit. All of it."
6. Stock headings like "The Problem" and "What it Does".
7. Punchy headings with a colon in them.
8. Snappy section headings of a kind people didn't use to write.
9. Setup, then a one-line punch paragraph: "But that's backward."
10. Signposts: "here's the kicker", "let that sink in".
11. One or two words of fluff, then a colon, then the actual statement.
12. List items that each start with a bolded summary.
13. Unicode arrows, and a table at the end.
14. A summary for every subsection and another for the document.
15. "Quietly".
16. Rhetorical questions used as transitions.
17. Tools described as if they had feelings or intentions.
18. Vocabulary: "delve", "in service of", "load-bearing".
19. A zinger every third or fourth sentence.
20. Padding: a post that could have been four paragraphs.
21. No motive: a slick infodump that never says why the author cared.

Frequency is the tell. One of these in a post is normal. The same move in every
paragraph is not.

## Plain-style authors and their mechanics

- Julia Evans, [Why pipes sometimes get "stuck"](https://jvns.ca/blog/2024/11/29/why-pipes-get-stuck-buffering/):
  opens with the failing command, lowercase literal headings, "I think" with
  the reason attached, "I'm not 100% sure whether this is something you can
  always rely on or not."
- Dan Luu, [How web bloat impacts users with slow devices](https://danluu.com/slow-device/):
  long sentences full of numbers and qualifiers, states the limits of his
  method, no wrap-up.
- Simon Willison: "I think hard budget caps need to be the default." States the
  counterargument and answers it in a sentence.
- matklad, [Use long options in scripts](https://matklad.github.io/2025/03/21/use-long-options-in-scripts.html):
  the rule, an example, the reason, then stops.
- Drew DeVault: "The system works but it's pretty buggy and some parts of it
  are quite slapdash."

## Writing guides

- https://notes.eatonphil.com/2024-04-10-what-makes-a-great-tech-blog.html
- https://jvns.ca/blog/confusing-explanations/
- https://jvns.ca/blog/2020/11/15/simple-explanations-without-sounding-condescending/
- https://danluu.com/writing-non-advice/
- https://paulgraham.com/useful.html and https://paulgraham.com/talk.html
- https://reasonablypolymorphic.com/blog/writing-technical-posts
- https://developers.google.com/tech-writing/one/ (short sentences, paragraphs,
  clear sentences, active voice, words)
- https://rodarmor.com/blog/ for the deep-dive register the author asked for in
  the `just-lsp` post: starts on the subject, one short lead-in per code block,
  blunt about limits, ends without a recap.

## Bad and plain pairs

| Bad | Plain |
|---|---|
| "Every Mac starts as a blank slate. Mine doesn't stay one." | "I keep my Mac setup in a Nix flake so a new machine takes one command." |
| "nix-darwin isn't a package manager, it's a philosophy." | "nix-darwin applies a Nix config to macOS: packages, defaults, launchd services." |
| "Homebrew happily forgets; Nix never does." | "Homebrew doesn't record why I installed something. The flake lists every package." |
| "I ran the rebuild. It worked. First try." | "The first rebuild worked." |
| "Configuration is documentation that runs." | "When I forget how I set key repeat, I read `defaults.nix`." |
| "The Dock: A Love Story" | "Dock settings" |
| "Here's the thing: flakes pin everything." | "Flakes pin nixpkgs in a lock file." |
| "Your mileage may vary." | "I haven't tested this on Intel Macs." |
| "It's fast, reproducible, and elegant." | "A rebuild takes about twenty seconds." |
| "I don't configure my Mac. I describe it." | "The config is at <link>. I left out secrets management." |
