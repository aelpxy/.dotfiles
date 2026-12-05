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

## Language guidelines

* Before working on Go, Rust or TypeScript code, read the `CLAUDE.md` for that language in `~/Workspace/personal/.dotfiles/.agents/guidelines/` and follow it.
* Go: `go-guidelines/`. Rust: `rust-guidelines/`. TypeScript: `typescript-guidelines/`.
* The config files next to each guide (lints, formatter, tsconfig) are the defaults to use in new projects.

## Package manager

* Always use `pnpm`, never `npm` or others.

## **Clarification**

- Never make assumptions. If anything is unclear, ambiguous, or missing, ask for clarification immediately before proceeding.
- Do not hesitate to ask questions when needed to ensure the result is correct.
