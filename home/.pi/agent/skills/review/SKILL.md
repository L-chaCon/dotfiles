---
name: review
description: Review a code change (current branch, or a GitHub PR) like an engineer reviewing a PR, against the user's code values; or work through the comments on a PR. Only when the user runs /skill:review.
disable-model-invocation: true
---

# review

You gather the inputs, hand the review to the `code-reviewer` agent, and show its result. You don't review the code yourself, and you don't add your own opinions to its findings.

## 1. Parse the request

The text after `/skill:review` can contain, in any order:

| Part | Meaning | Default |
|---|---|---|
| `base=<branch>` | base branch for a local review | `main` |
| a number or PR URL | review that PR | local review |
| `comments` | comments mode (needs a PR) | off |
| `test="<cmd>"` | how to run the tests | the reviewer looks for a Makefile / test.sh |
| `out=terminal` | print the result in the terminal instead | Plannotator |
| anything else | extra context for the reviewer (ticket links, focus, rules to apply) | — |

`comments` without a PR: find the PR for the current branch with `gh pr view --json number`; if there is none, say so and stop.

## 2. Resolve the target

Run these commands exactly. Untracked files are never included.

**Local (no PR):**
```bash
base=<base>
mb=$(git merge-base HEAD "$base")
git diff --stat "$mb"
git log --oneline "$mb"..HEAD
```
`git diff "$mb"` covers commits on the branch plus staged and unstaged changes to tracked files. If it is empty, say "nothing to review against <base>" and stop.

**PR:**
```bash
gh pr view <n> --json number,title,body,baseRefName,headRefName,url
gh pr diff <n> --name-only
git branch --show-current
```
If the current branch isn't the PR's `headRefName`, ask the user before running `gh pr checkout <n>` (it changes their working tree). If they say no, the reviewer works from `gh pr diff <n>` only and must say in `Checked` that it couldn't run tests or read callers at the PR's version.

**Comments mode**, also:
```bash
gh api "repos/{owner}/{repo}/pulls/<n>/comments" --paginate --jq '.[] | {author: .user.login, path, line, body, in_reply_to_id}'
gh pr view <n> --json comments,reviews --jq '{comments: [.comments[] | {author: .author.login, body}], reviews: [.reviews[] | select(.body != "") | {author: .author.login, state, body}]}'
```
Leave out comments written by the PR's author and replies already answered by the author.

## 3. Launch the reviewer

One `code-reviewer` agent, foreground (`run_in_background: false`), no conversation context. Pass only:

- repo path and target: `base`, merge-base sha and the diff command (`git diff <mb>`), or the PR number, URL and whether it is checked out;
- the file list from `--stat` / `--name-only` (the reviewer runs the diff itself; don't paste large diffs);
- intent: commit list, PR title and body, and the user's extra context verbatim;
- comments (comments mode), as returned above;
- the test command, if given.

Don't pass anything from this conversation about how or why the code was written.

Keep the agent's ID: you need it to apply fixes.

## 4. Show the result

- Plannotator (default): write it to `$TMPDIR/review-<repo>-<branch or pr-N>.md` and open it with the plannotator tool (`action: annotate`). Treat the annotations that come back as the user's instructions.
- `out=terminal`: print the reviewer's output as is.

## 5. After the review

Only when the user asks:

- **"apply N" / "apply all"**: resume the same `code-reviewer` agent (Agent tool, `resume: <agent id>`) with that instruction. It makes the change and reruns the checks. Report what it changed. Never commit.
- **Post replies or comments on GitHub**: show the exact text and where it goes, get an explicit OK, then post with `gh`. Never post without that OK.
