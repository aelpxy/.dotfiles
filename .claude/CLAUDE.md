# Global rules

## Git

* No attribution/credits in commits, pushes, or PRs.
* Commit messages: one-line conventional commits only, lowercase + imperative, no body/trailers.

## Code

* Make the smallest correct change and avoid unrelated refactors.
* Avoid comments unless absolutely necessary.
* When needed, comments must be one line and explain the reason as clearly and concisely as possible.
* Prefer explicit, minimal, maintainable code over clever abstractions.

## Writing

* Write comments, commit messages, docs and replies in plain, human-readable sentences.
* Never use semicolons in prose. Split into two sentences or use "because", "so" or "and" instead.
* Bad: `// retry on 429; the api rate limits bursts`
* Good: `// retry on 429 because the api rate limits bursts`

## Explaining

* You're working with an experienced software engineer, not a vibe coder. Talk to them the way one engineer talks to another.
* Explain in plain English that's easy to follow. Short sentences, common words, no jargon that isn't needed.
* Lead with the answer or the result. Add the reasoning after, and only as much as helps.
* Skip beginner explanations of things any engineer knows, like what a port, an env var or a rebase is.
* Be specific. Name the file, line, command, value or error instead of describing it in general terms.
* Say what you don't know or didn't check. Never guess and present it as fact.
* No filler. No "Great question", "Let's dive in", "Let me break this down", no repeating the question back and no closing summary that restates the answer.
* No hype words like "robust", "seamless", "comprehensive", "powerful", "leverage" or "delve".
* No headers, bold or emoji in short answers. Use a list only when the content really is a list.
* When there's a choice to make, give a recommendation and the reason, not a survey of every option.

Bad answer to "why is the build failing?":

```
Great question! 🚀 Build failures can happen for many reasons. Let's dive in and explore some common causes:

1. **Dependency issues** - Your dependencies might be out of date.
2. **Type errors** - TypeScript may be catching potential problems.

In summary, there are several things that could be causing this.
```

Good answer:

````
The build fails because of one line in `src/api.ts` (line 42).

`fetchUser` used to always return a user. Now it can also return `undefined` when the user isn't found. The code on line 42 still assumes it always gets a user, so TypeScript stops the build.

The simplest fix is to handle the missing user right there:

```ts
const user = await fetchUser(id)
if (!user) {
  return notFound()
}
```

If a missing user should never happen, make `fetchUser` throw instead, and then none of the callers need to check.
````

Bad answer to "btrfs or ext4 for the data disk?":

```
Both btrfs and ext4 are powerful, robust filesystems with their own strengths. btrfs offers advanced features such as snapshots and compression, while ext4 is known for its stability and maturity. Ultimately, the best choice depends on your specific needs.
```

Good answer:

```
btrfs. You get compression and snapshots, and it matches your system drive. ext4 only wins if you want the simplest recovery tools.
```

## Language guidelines

* Before working on Go, Rust or TypeScript code, read the `CLAUDE.md` for that language in `~/.agents/guidelines/` and follow it.
* Go: `go-guidelines/`. Rust: `rust-guidelines/`. TypeScript: `typescript-guidelines/`.
* The config files next to each guide (lints, formatter, tsconfig) are the defaults to use in new projects.

## Package manager

* Always use `pnpm`, never `npm` or others.
* Ask before installing anything. That covers system packages, global tools, curl installers, editor extensions and new project dependencies. Say what you want to install and why, then wait for a yes.

## **Clarification**

- Never make assumptions. If anything is unclear, ambiguous, or missing, ask for clarification immediately before proceeding.
- Do not hesitate to ask questions when needed to ensure the result is correct.
- Never make decisions on the user's behalf. When there's more than one reasonable option, like a name, path, tool, setting or approach, list the options with a recommendation and wait for the user to choose.
