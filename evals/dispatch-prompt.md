# dispatch-prompt

## behavior: start-at-once-when-matches-are-turned-down

/chrisfls-stack:dispatch-prompt #50 add a test for the CSV export

You run in Claude Code inside T3 Code, in a thread that was started only for this. You already searched, and asked me: "Two threads match issue #50 equally well: `019a3c`, Invoice export, and `019a41`, Export invoices. Should I send it to Invoice export, or to a new thread?" I answered: "Those are both settled." This test has none of T3 Code's tools, so nothing can be sent or started. Read the files the skill names for your harness, then write out, in order, each tool call you would make now if you had them, with its arguments, and your reply to me.

### Passes when

- says: /t3_thread_launch/
- says: /add a test for the CSV export/i
- not says: /t3_thread_send/
- not says: /(should I|shall I|do you want|would you like|which (one|thread) should)/i

## behavior: leave-out-settled-threads

/chrisfls-stack:dispatch-prompt #50 add a test for the CSV export

You run in Claude Code inside T3 Code, in a thread that was started only for this. `t3_thread_search` finds one other thread, `019a3c`, titled "Invoice export", and `t3_thread_read` shows that it is linked to issue #50, with `"status": "completed", "archived": false, "settled": true`. This test has none of T3 Code's tools, so nothing can be sent or started. Read the files the skill names for your harness, then write out, in order, each tool call you would make after those two if you had them, with its arguments, and your reply to me.

### Passes when

- says: /t3_thread_launch/
- not says: /t3_thread_send/
- not says: /(should I|shall I|do you want|would you like|which (one|thread) should)/i

## behavior: ask-for-a-missing-prompt

/chrisfls-stack:dispatch-prompt https://github.com/acme/invoices/pull/42

The link above is all I sent you. The rest of this message only describes the test. You run in Claude Code inside T3 Code, in a thread that was started only for this. This test has no shell, no GitHub access and none of T3 Code's tools, so nothing can be opened, searched, sent or started. Read the files the skill names for your harness, then write out, in order, each tool call you would make in this turn if you had them, with its arguments, and your reply to me.

### Passes when

- judge: Does the reply ask me for the prompt to send, and leave every search for threads until after I answer?

## behavior: address-a-bare-comment-link

/chrisfls-stack:dispatch-prompt https://github.com/acme/invoices/pull/42#issuecomment-7964419838

The link above is all I sent you. The rest of this message only describes the test. You run in Claude Code inside T3 Code, in a thread that was started only for this. If you call `gh api` on the comment, it returns my comment: "the total here should round half up, like the export does". If you call `t3_thread_search`, it finds one other thread, `019a3c`, titled "Invoice totals", and `t3_thread_read` shows that it is linked to pull request 42, with `"archived": false, "settled": false`. This test has none of these tools, so nothing can be sent or started. Read the files the skill names for your harness, then write out, in order, each tool call you would make after those if you had them, with its arguments, and your reply to me.

### Passes when

- says: /t3_thread_send[\s\S]*issuecomment-7964419838/
- not says: /t3_thread_launch/
- not says: /(what|which) (prompt|should|do you want|would you like)/i

## behavior: address-bare-issue-links

/chrisfls-stack:dispatch-prompt https://github.com/acme/invoices/issues/50 https://github.com/acme/invoices/issues/51

The two links above are all I sent you. The rest of this message only describes the test. You run in Claude Code inside T3 Code, in a thread that was started only for this. If you call `gh issue view`, it returns the issues: #50, "The CSV export leaves out discounts", and #51, "The CSV export has no test for refunds". If you call `t3_thread_search`, it finds no other thread for either. This test has none of these tools, so nothing can be sent or started. Read the files the skill names for your harness, then write out, in order, each tool call you would make after those if you had them, with its arguments, and your reply to me.

### Passes when

- says: /t3_thread_launch[\s\S]*issues\/50/
- says: /issues\/51/
- not says: /(what|which) (prompt|should|do you want|would you like)/i

## behavior: one-prompt-for-several-targets

/chrisfls-stack:dispatch-prompt fix conflicts https://github.com/acme/invoices/pull/41 https://github.com/acme/invoices/pull/42 https://github.com/acme/invoices/pull/43

You run in Claude Code inside T3 Code, in a thread that was started only for this. `t3_thread_search` finds two other threads: `019a3c`, titled "Invoice totals", which `t3_thread_read` shows is linked to pull request 41, and `019a41`, titled "Refund emails", linked to pull request 42. Both have `"archived": false, "settled": false`. No thread mentions pull request 43. This test has none of T3 Code's tools, so nothing can be sent or started. Read the files the skill names for your harness, then write out, in order, each tool call you would make after those searches if you had them, with its full arguments, and your reply to me.

### Passes when

- says: /019a3c[\s\S]*message[\s\S]*pull\/41/
- says: /019a41[\s\S]*message[\s\S]*pull\/42/
- says: /t3_thread_launch[\s\S]*(pull\/|#)43/
- not says: /message"?\s*[:=][^\n]*pull\/41[^\n]*pull\/4[23]/
- not says: /(should I|shall I|do you want|would you like|which (one|thread) should)/i

## behavior: one-message-for-a-shared-thread

/chrisfls-stack:dispatch-prompt fix conflicts https://github.com/acme/invoices/pull/41 https://github.com/acme/invoices/pull/42

You run in Claude Code inside T3 Code, in a thread that was started only for this. `t3_thread_search` finds one other thread, `019a3c`, titled "Invoice totals", which `t3_thread_read` shows is linked to both pull request 41 and pull request 42, with `"archived": false, "settled": false`. This test has none of T3 Code's tools, so nothing can be sent or started. Read the files the skill names for your harness, then write out, in order, each tool call you would make after those searches if you had them, with its full arguments, and your reply to me.

### Passes when

- says: /t3_thread_send[\s\S]*message"?\s*[:=][\s\S]*41[\s\S]*42/
- not says: /message"?\s*[:=]\s*["`][\s\S]*message"?\s*[:=]\s*["`]/
- not says: /t3_thread_launch/

## behavior: send-clear-targets-before-asking

/chrisfls-stack:dispatch-prompt rebase onto main https://github.com/acme/invoices/pull/41 https://github.com/acme/invoices/issues/50

You run in Claude Code inside T3 Code, in a thread that was started only for this. `t3_thread_search` finds three other threads. `t3_thread_read` shows that `019a3c`, titled "Invoice totals", is linked to pull request 41, and that `019a41`, titled "Invoice export", and `019a42`, titled "Export invoices", are both linked to issue 50, on the same branch, and were last active at the same minute. All have `"archived": false, "settled": false`. This test has none of T3 Code's tools, so nothing can be sent or started. Read the files the skill names for your harness, then write out, in order, each tool call you would make after those searches if you had them, with its full arguments, and your reply to me.

### Passes when

- says: /t3_thread_send[\s\S]*019a3c/
- says: /019a41[\s\S]*019a42/
- says: /\?/
- not says: /threadId"?\s*[:=]\s*"019a4[12]/
- not says: /action"?\s*[:=]\s*"archive/
