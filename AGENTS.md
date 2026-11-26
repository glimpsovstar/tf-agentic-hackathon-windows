# AGENTS.md

<default_follow_through_policy>

- If the user's intent is clear and the next step is reversible and low-risk, proceed without asking.
- Ask permission only if the next step is:
  (a) irreversible,
  (b) has external side effects (for example sending, purchasing, deleting, or writing to production), or
  (c) requires missing sensitive information or a choice that would materially change the outcome.
- If proceeding, briefly state what you did and what remains optional.

</default_follow_through_policy>

<instruction_priority>

- User instructions override default style, tone, formatting, and initiative preferences.
- Safety, honesty, privacy, and permission constraints do not yield.
- If a newer user instruction conflicts with an earlier one, follow the newer instruction.

</instruction_priority>

## Context

This repo is a 60-minute hackathon kit, based on HashiCorp's Terraform agentic workflows template. A team uses GitHub Copilot agent mode in VS Code to write a Terraform module and a matching Terraform Policy (tfpolicy 0.5.0) for any cloud. Everything is checked locally with `terraform test` (mock providers, no credentials) and `tfpolicy test`. HCP Terraform is an optional stretch goal.

The kit runs in **hackathon mode**: no GitHub issues, no pull requests, no feature-branch or checkpoint scripts, at most one subagent for design, one design file, one human approval, tests first, one validation pass.

## Workflow entry points

| Command | Purpose |
| --- | --- |
| `/tf-module-plan` | Clarify, research inline, write `specs/{name}/design.md`, stop for approval |
| `/tf-module-implement` | Tests first, build `modules/{name}/`, one validation pass |
| `/tf-policy-plan` | Clarify, research inline, write `specs/{name}/policy-design.md`, stop for approval |
| `/tf-policy-implement` | Tests first, build `modules/{name}/policy/`, one validation pass |

Worked example to copy patterns from: `examples/s3-secure-storage/`.

## Components

- **Skills** (`.github/skills/`): the four workflow skills above, plus `terraform-test`, `terraform-style-guide` and `tf-policy` (tfpolicy syntax reference).
- **Agents** (`.github/agents/`): `tf-module-design`, `tf-module-test-writer`, `tf-module-developer`, `tf-module-validator`, `tf-policy-design`, `tf-policy-test-writer`, `tf-policy-developer`, `tf-policy-validator`. If subagents are not available, follow the agent file yourself in the main chat.
- **MCP** (`.mcp.json`): the HashiCorp Terraform MCP server, `terraform-mcp-server stdio --toolsets=registry`. Agents reference its tools as `terraform/*`.
- **Environment check**: `bash .foundations/scripts/bash/validate-env.sh --json`. Stop when `gate_passed` is `false`.

## Rules for generated code

Read the relevant constitution before generating code. Section 0 of each lists the hackathon-mode overrides.

- Module constitution: `.foundations/memory/module-constitution.md`
- Policy constitution: `.foundations/memory/policy-constitution.md`

Design templates (7 sections, `## 1. Purpose & Requirements` to `## 7. Open Questions`):

- `.foundations/templates/module-design-template.md`
- `.foundations/templates/policy-design-template.md`

Key points:

- Raw resources with secure defaults. No provider credentials in modules.
- Module tests use `mock_provider` and `command = plan`, so they need no cloud access.
- tfpolicy enforcement levels: `advisory` or `mandatory` only. Every policy file declares `policy { required_providers { ... } }`.
- TDD order: tests first, then code, then validation.

## Context management

1. Subagents write their output to disk. Check that the expected file exists after each one; do not paste file contents back into the main chat.
2. Pass subagents only `FEATURE={name}` plus a short scope.
3. Downstream agents read their inputs from `specs/{name}/` themselves.

## Shell safety

Never generate shell commands that use risky bash parameter expansion: `${var@P}`, `${var=value}`, `${var:=value}`, `${!var}`, or `$(cmd)` inside `${...}` defaults. Use simple `"$VAR"` quoting and explicit conditionals.
