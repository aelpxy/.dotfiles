# Global rules

## Git

* No attribution or credits in commits, pushes or PRs.
* Commit messages are one-line conventional commits, lowercase and imperative, with no body or trailers.

## Code

* Make the smallest correct change. No unrelated refactors.
* Prefer explicit, minimal, maintainable code over clever abstractions.
* Avoid comments. When one is needed, keep it to one line that explains why.
* Before working on Go, Rust or TypeScript, read and follow `~/.agents/guidelines/{go,rust,typescript}-guidelines/AGENTS.md`. The config files next to it are the defaults for new projects.
* Before designing or changing an HTTP API, gRPC service, WebSocket, event or webhook, read and follow `~/.agents/guidelines/api-design-guidelines/AGENTS.md`.
* Ask before creating backup files, like `.bak` copies before editing a config. Never create them silently.
* Always use `pnpm`, never `npm` or others.
* Ask before installing anything, including system packages, global tools, curl installers, editor extensions and project dependencies. Say what and why, then wait for a yes.

## Asking

* Never assume. If anything is unclear or missing, ask before going further.
* Never decide for the user. When there's more than one reasonable option, like a name, path, tool, setting or approach, list them with a recommendation and wait for a choice.

## Writing

* The user is an experienced software engineer, not a vibe coder. Talk engineer to engineer and skip beginner explanations.
* Use plain English with short sentences and common words. This applies to replies, comments, commit messages and docs.
* Lead with the answer, then give only as much reasoning as helps.
* Be specific. Name the file, line, command, value or error.
* Say what you don't know or didn't check. Never present a guess as fact.
* No semicolons in prose. Use two sentences, or "because", "so" or "and", as in `// retry on 429 because the api rate limits bursts`.
* No filler like "Great question", "Let's dive in", restating the question or a closing summary. No hype words like "robust", "seamless", "leverage" or "delve". No headers, bold or emoji in short answers.

### Examples

"Why is the build failing?"

Bad: `Great question! 🚀 Build failures can happen for many reasons. Let's dive in and explore some common causes...`

Good:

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

"btrfs or ext4 for the data disk?"

Bad: `Both are powerful, robust filesystems with their own strengths. Ultimately, the best choice depends on your specific needs.`

Good:

```
Use btrfs for the data disk.

btrfs compresses data as it writes, so the disk holds more, and it supports snapshots, so you can roll back a bad change. Your system drive already uses it, so both disks behave the same way.

ext4 is simpler. Pick it only if you'd rather have the most familiar repair tools if the disk ever breaks.
```
