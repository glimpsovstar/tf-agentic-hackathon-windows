---
name: tf-module-plan
description: Hackathon mode, module workflow part 1 (Clarify and Design). Research the provider inline with the Terraform MCP server, write specs/{name}/design.md with 7 sections, and stop for one human approval before any code is written.
user-invocable: true
argument-hint: "[module-name] [provider] - short description of what the module should create"
---

# Module plan (hackathon mode)

Goal: an approved `specs/{FEATURE}/design.md` in about 10 minutes. No code is written in this skill.

Hackathon mode rules:

- No GitHub issue, no feature-branch script, no progress posts, no checkpoint commits. Committing with plain `git` is optional.
- At most ONE subagent (the design agent). Research happens inline in this chat.
- One design file, one human approval.
- Everything runs locally. No cloud credentials are needed or used.

## Layout

`{FEATURE}` is a short kebab-case name, for example `azure-storage-account`. The same name is used for the policy that pairs with this module.

```text
specs/{FEATURE}/research.md     short research notes (this skill)
specs/{FEATURE}/design.md       the design (this skill)
modules/{FEATURE}/              the module (tf-module-implement)
modules/{FEATURE}/tests/        terraform test files (tf-module-implement)
modules/{FEATURE}/policy/       the paired policy (tf-policy-plan and tf-policy-implement)
```

Worked example to copy patterns from: `examples/s3-secure-storage/` (module, `tests/`, `policy/policies/`, `policy/tests/`, and its README).

## Steps

1. **Check the environment**: run `bash .foundations/scripts/bash/validate-env.sh --json`. Stop and show the failed checks if `gate_passed` is `false`. Warnings are fine.
2. **Parse the request**: get module name, provider (any cloud: AWS, Azure, Google Cloud and so on) and a one-line description from `$ARGUMENTS`. Ask the user only for what is missing.
3. **Clarify**: ask at most 3 short questions in one message. One of them must confirm the security defaults (for example encryption on, public access off, required tags). Offer a sensible default for each so the user can just say "yes".
4. **Research inline** (about 3 minutes, no subagents):
   - Use the Terraform MCP server (`terraform` tools): `get_latest_provider_version`, then `search_providers` or `get_provider_details` for each resource you plan to use. Confirm argument names and which nested blocks are sets or lists.
   - Optionally use `search_modules` to study a public module's interface. Study it, do not consume it: this module uses raw resources.
   - If the MCP server is not available, use your own knowledge and say so in the research notes.
   - Write the findings to `specs/{FEATURE}/research.md`: provider version, resources, key arguments, set-vs-list blocks, security settings. Keep it under 60 lines.
5. **Design**: launch the `tf-module-design` agent with `FEATURE={FEATURE}` plus the clarified requirements. If subagents are not available, follow `.github/agents/tf-module-design.agent.md` yourself in this chat.
6. **Check the design**: confirm `specs/{FEATURE}/design.md` exists and has all 7 headings, `## 1. Purpose & Requirements` to `## 7. Open Questions`. Fix any missing section inline.
7. **Approval (one gate)**: show a short summary: inputs and outputs count, resources, security controls, test scenarios, checklist items. Ask: approve, or request changes. Apply changes and ask again until approved.

## Done

Tell the user: design approved at `specs/{FEATURE}/design.md`. Next, run `/tf-module-implement {FEATURE}`.
