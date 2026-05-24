---
description: Stage and commit current change with proper commit message
allowed-tools: Bash(git add:*), Bash(git status:*), Bash(git diff:*), Bash(git branch:*), Bash(git log:*), Bash(git commit:*)
---

## Context

- Current git status: !`git status`
- Current git diff (staged and unstaged changes): !`git diff HEAD`
- Current branch: !`git branch --show-current`
- Recent commits: !`git log --oneline -10`

## Your Task

Stage and commit current change with proper commit message.

- Use conventional commits.
- Focus on the more important changes, like new feature, refactoring and bug fixes. Do not mention trivial things like formatting, writing comments and docs or tests.
- Focus on why the change is made and its impact. If there are unobvious pros and cons, explain them.
- Max line length of commit message is 100.
- LEAVE OUT YOUR SIGNATURE.
