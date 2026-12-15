<p align="center"><img src="assets/logo.svg" alt="lineone" width="280"></p>

A writing coach for Claude Code that gets you from a blank page to a first sentence of your own, then helps only by asking questions. It never writes, rewrites or suggests wording for your draft. Built for people who stall at the blank page. English and Serbian (latinica with or without diacritics, and Cyrillic).

## Status

Early. It is built for one person's 3-week trial and has not been used on a real post yet. It runs only inside Claude Code. A minimal drafting screen (one question, one text box, dark mode) is designed as a mockup but not built.

## How a session goes

1. Start (with a topic or without): the first question is "What happened, in one sentence, like you'd tell a friend?"
2. You answer in your own words, however rough; if you stall, a short nudge and then a concrete question.
3. The second question is "What's the one thing you'd want a reader to remember?"
4. You get a draft file and write in your own editor; the coach stays quiet until you say done.
5. If the draft is only one line, one question asks what happened next.
6. Up to 3 feedback rounds, one question each that quotes your draft.
7. Exit check: you write the short version from memory.
8. If it contradicts the draft, the coach says so by quoting both.
9. Close: who wrote it (me / assisted / AI-written), and which questions were useful.

## Install

```sh
git clone https://github.com/djolex999/lineone.git ~/.claude/skills/lineone
```

Run `/lineone` in Claude Code.

Optional, to pick from an ideas file:

```sh
ln -s /path/to/your/ideas.md ~/.lineone/post-ideas.md
```

With no topic, lineone offers the titles of ideas whose `Status:` line contains `waiting:` and `words`. An entry looks like this:

```md
- **Title** (project): body
  - Status: waiting: my words
```

It only shows titles, never bodies.

## Where your data lives

Everything is under `~/.lineone/` (or `$LINEONE_HOME`): `profile.md` (up to 5 recurring habits with dates seen), `ledger.md` (one row per post: date, title, who wrote it, whether a first sentence came in session 1, questions asked, useful ones), `session.md` (the one open post), and `drafts/`. It is plain markdown, and nothing leaves your machine except what Claude Code itself sends to Claude.

## The one rule

lineone never writes, rewrites or suggests wording for your draft. If you ask it to write, it declines once, briefly, and says plain Claude outside the skill will write if you ask. It cannot stop you from doing that and does not try; the ledger is the honest record of who wrote what.

## What the evidence says

One study supports the idea: Bastani et al., PNAS 2025 (about 1,000 high school math students in Turkey). Students who practiced with a plain ChatGPT-style tutor did better while they had it and 17% worse than the control group once it was taken away. A tutor built to give hints and not answers largely removed that harm. That shows less harm, not that a hint-only tutor makes you better.
Other things I read were small preprints or correlational surveys, so I'm not relying on them.
Not established: that these results carry over from math to writing, whether feedback during a draft beats feedback after it, and whether an AI writing coach helps people with ADHD. I found no trial of that. lineone does not claim to treat or help any condition.

## Checks

`sh tests/check.sh selftest` is free and offline. `sh tests/check.sh run <scenario>` runs one scenario; the ids are the folders in `tests/scenarios/`. Each run sends a few short turns to Claude and spends real usage. Replies vary, so a scenario that fails once and passes on rerun is flaky, not a pass. Some checks, such as tone, need a person to read the transcript the runner prints. The runner denies access to your real `~/.lineone`.

## Reading the 3-week trial

- Posts drafted by me, the first-sentence rate and the useful-question rate come from `sh tests/check.sh summary ~/.lineone/ledger.md`.
- "A habit appears less" is read from the dates in `profile.md`.
- "The coach writes sentences anyway" is checked with `sh tests/check.sh rewrites <saved transcript>` (phrase list only) plus reading it.
- Whether a post meets my blog rules and the blind reread of an early and a late post are my own judgment and are not recorded by the tool.

## License

MIT, see LICENSE.
