## One thread per target, new ones included

`stay-in-your-lane` keeps each ticket's work in its own thread, so two issues that no thread works on start two threads. A user who wants one thread for both can say so in the request.

## One message for a thread that several targets share

Two messages to one thread would queue two turns. The first turn would not know of the second target, although the same change may settle both.

## Send the clear ones first

Waiting for an answer about one target would stall the others, which need no answer. All the unclear targets go into one question, so that the user answers once.

## Quote only the thread's own part

`trust-but-verify` has a sent task quote the user's request word for word. In the first test runs, some agents quoted the whole request to every thread, links of the other pull requests included, so three threads could each have worked on all three. Each thread gets the words about its own target.

## Provisional names

- `dispatch-to-several-threads`: the name of this change folder and its branch, which the user has not chosen.
