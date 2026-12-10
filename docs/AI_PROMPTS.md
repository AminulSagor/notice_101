# AI usage log

Tool: Claude Code (Claude Opus 5.5). The prompts below are listed one by
one, in the order they were sent. The assessment brief PDF was attached to
the first prompt.

## Prompt 1

> can you implement each everthing for me link pushing to git and all the
> rule ??ask me if you have any confussion otherwise just implement it

Attached: `Assessment Brief.pdf`.

The AI asked two questions: where to push (no GitHub CLI was installed) and
whether the mock API delay should be 5 seconds or 0.5 seconds, since the
brief says both.

## Prompt 2

> tell me in short

## Prompt 3

> (pasted the empty GitHub repository page for
> `https://github.com/AminulSagor/notice_-101`)
>
> use 5 second

## Prompt 4

> do not buld or test

## Prompt 5

> just do the coding i will manually do the thing but do the push as asked

## Prompt 6

> all coding part done??

## Prompt 7

> can you recheck the doc if anything missing add them

Attached: `Assessment Brief.pdf` again.

## Prompt 8

> do it with best effort

The AI rechecked the brief point by point and added: pull to refresh on the
error view, a guard so a double tap does not open and close a card, and
kept the selected chip and open card alive across reloads.

## What the AI did and what I checked

- Wrote the code, translations, mock data, README and this log.
- Did not run the app, `build_runner`, `flutter analyze` or the tests, as
  asked in prompts 4 and 5. I run those myself (see README, How to run).
- Made the git commits and pushed to the repository above.
