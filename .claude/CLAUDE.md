# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

# Project overview

This repository is a learning project for Claude Code.

## Goals
- Build features safely
- Prefer small, reviewable changes
- Explain plans before major edits
- Run tests after code changes

## Stack
- Server-side: Python

## Coding rules
- Prefer clear, simple implementations
- Do not change unrelated files
- When editing APIs, update tests
- When unsure, inspect existing patterns first

## Gemma local review

A PostToolUse hook runs a local Gemma model after every Edit or Write, logging output to `.claude/gemma-review.log`.

After implementing changes, read the log file and evaluate Gemma's findings:
- If Gemma flags a real bug or security issue, fix it immediately and note it in the response
- If Gemma's suggestion is a false positive or stylistic opinion, briefly explain why it was dismissed and continue
- The final call is yours — Gemma is a lightweight second opinion, not an authority

## Workflow

For every code change, including minor fixes:

1. Use the planner agent to inspect the codebase and produce a short plan
2. Use the implementer agent to make the approved changes
3. Read `.claude/gemma-review.log` and act on any real issues flagged
4. Use the reviewer agent to review the result
5. Summarize files changed, validation, and remaining risks

## Agent usage rules

- Always use the planner agent before any code change, no matter how small
- Always use the implementer agent for the actual code edits — never edit directly
- Always use the reviewer agent after every code change — no exceptions
- Do not skip validation if tests or lint commands are available

## Application overview

See docs/app.md for full system description.
