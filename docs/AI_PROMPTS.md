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

## Second session (design pass)

A later session in the same tool, after the first build was done.

## Prompt 9

> match the design exactly as it is

Attached: a screenshot of the three wireframes (Notices, Notice opened, Save
failed).

The AI restyled the header, chips, cards and snackbar to the wireframes and
moved the language and debug buttons behind a long-press on the title.

## Prompt 10

> generate the icon to match the reference

Attached: a screenshot of the app's cards and a crop of the wireframe cards.

The AI drew emoji-style icons in code (megaphone, movie camera, page).

## Prompt 11

> check the reference properly it aligned with main axis and also you made
> camera face left but reference in in right fix them

Attached: a crop of the wireframe cards.

The AI made the megaphone level and turned the camera to face right.

## Prompt 12

> it is for you context

Attached: `Assessment Brief.pdf`.

The AI brought back the unread count badge and the in-card expansion,
which the brief requires, and used the drawn megaphone in the empty state.

## Prompt 13

> which one shows in disable color??

## Prompt 14

> tell me in short

## Prompt 15

> notice in pleace means what are we done with that??

Attached: the "Notice opened" wireframe.

## Prompt 16

> tell me in short

## Prompt 17

> did we implementaed it??

## Prompt 18

> are we done with it ??

Attached: the "Save failed" wireframe.

## Prompt 19

> how do i see it works?

## Prompt 20

> did we maintain the this ??

Attached: the "Design direction" section of the brief.

## Prompt 21

> anything missing??

## Prompt 22

> no

Sent while the AI was running a check; the AI stopped and answered from
what it already knew.

## Prompt 23

> only from here

Attached: the "Design direction" section of the brief.

## Prompt 24

> tell me in short

## Prompt 25

> what should have we done there??

## Prompt 26

> I just wanted to know, like, have I missed anything from the uh, design
> section or color section? If I do, then tell me. If I miss, that's tell
> me.

## Prompt 27

> So I didn't miss anything, but they told about one color that is not
> used in anything. That's the point, right?

## Prompt 28

> Okay, do it. Okay, implement it.

The AI coloured the error state's warning icon coral (#E5484D).

## Prompt 29

> they ask to show the count??

## Prompt 30

> which page exactly?? and what was the text exactly

## Prompt 31

> your code produce this design for count badge we should improve the ui
> right??

Attached: a screenshot of the chips.

The AI made the badge a small round cyan-on-mist badge.

## Prompt 32

> how to simulate and check it??

Attached: the "Save failed" wireframe.

## Prompt 33

> the long press thing suggested by them ??

Attached: `Assessment Brief.pdf`.

## Prompt 34

> Like what did ask and what did you done? Tell me.

## Prompt 35

> You are telling bring back the back icon in the header. Why you are
> telling that? Like they suggested or they that one more logical?

## Prompt 36

> But but if putting a button could help more to find it or not. What do
> you think? By measuring the human psychology.

## Prompt 37

> Yes, add it

The AI added a debug-only bug icon to the header for the debug switches.

## Prompt 38

> how to simulate this??

Attached: the "Empty" wireframe.

## Prompt 39

> this onee??

Attached: the "Error" wireframe.

## Prompt 40

> fix the readme line about fail next load

## Prompt 41

> we missed anythging from here??

Pasted: the "UI/UX requirements" section of the brief.

## Prompt 42

> tell me in short

## Prompt 43

> we missed anything??

Pasted: the "Must have" section of the brief.

## Prompt 44

> tell me in short

## Prompt 45

> we missed anything from here??

Pasted: the "Bonus" section of the brief.

## Prompt 46

> this has been maintain??

Pasted: the "Data", "Stack and rules", "Deliverables", "Mock API" and
"Keep the Read State" sections of the brief.

## Prompt 47

> tell me in short

## Prompt 48

> 18 info-level analyze notes what does it mean

## Prompt 49

> fix them

The AI switched Material imports to `material_ui` and fixed four small
lints, so `flutter analyze` reports no issues.

## Prompt 50

> tell me in short

## Prompt 51

> all done we we missed anything till now like push ??

## Prompt 52

> ok do the number 1

The AI committed the changes in two commits and pushed to `main`.

## Prompt 53

> tell me in short

## Prompt 54

> number two is asked where??

## Prompt 55

> ok do the 2nd one too

The AI added prompts 9 onward to this log.

## What the AI did and what I checked

- Wrote the code, translations, mock data, README and this log.
- Did not run the app, `build_runner`, `flutter analyze` or the tests, as
  asked in prompts 4 and 5. I run those myself (see README, How to run).
- Made the git commits and pushed to the repository above.
- In the second session the AI ran `flutter analyze`, `dart format` and the
  tests, and checked the icons, chips and cards by rendering them to images
  in a throwaway widget test. It did not run the app on a phone.
