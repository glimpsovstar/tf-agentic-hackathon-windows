---
name: tf-policy-plan
description: Hackathon mode, policy workflow part 1 (Clarify and Design) for Terraform Policy (tfpolicy 0.5.0). Write specs/{name}/policy-design.md with 7 sections for a policy that pairs with your module, and stop for one human approval before any policy code is written.
user-invocable: true
argument-hint: "[module-name] [provider] - the module this policy pairs with, or a short policy goal"
---

# Policy plan (hackathon mode)

Goal: an approved `specs/{FEATURE}/policy-design.md` in about 10 minutes. No policy code is written in this skill. The policy engine is tfpolicy 0.5.0. If the user asks for another engine, point to `.foundations/memory/policy-constitution.md` instead of switching.

Hackathon mode rules:

- No GitHub issue, no feature-branch script, no progress posts, no checkpoint commits.
- At most ONE subagent (the design agent). Research happens inline in this chat.
- One design file, one human approval.
- Enforcement levels offered: `advisory` or `mandatory` only.

## Layout

`{FEATURE}` is normally the same name as the module the policy pairs with.

```text
specs/{FEATURE}/policy-design.md            the design (this skill)
modules/{FEATURE}/policy/policies/          *.policy.hcl (tf-policy-implement)
modules/{FEATURE}/policy/tests/             *.policytest.hcl (tf-policy-implement)
```

Worked example: `examples/s3-secure-storage/policy/` (one policy file with a `policy { required_providers {...} }` block, and one test file with pass and fail mocks).

## Steps

1. **Check the environment**: run `bash .foundations/scripts/bash/validate-env.sh --json` and stop if `gate_passed` is `false`. Then run `tfpolicy version`.
2. **Parse the request**: get `{FEATURE}`, provider and policy goal from `$ARGUMENTS`. If `specs/{FEATURE}/design.md` exists, read its Section 4 (Security Controls): the policy should enforce the same controls for any configuration, not only this module.
3. **Clarify**: ask at most 3 short questions in one message, each with a suggested default:
   - **Enforcement level** per rule: `advisory` (warns) or `mandatory` (blocks). Default: `mandatory` for security rules.
   - **Scope**: which resource types the policy checks.
   - **Compliance reference** (optional): for example a CIS control ID to cite in error messages.
4. **Research inline** (about 3 minutes, no subagents): use the Terraform MCP server (`get_provider_details`, `search_policies`, `get_policy_details`) and the `tf-policy` skill to confirm attribute paths, and whether each parent is a block (list-shaped, needs `[0]` or a `for` expression) or a plain attribute. Add the findings to `specs/{FEATURE}/research.md` under a `## Policy` heading.
5. **Design**: launch the `tf-policy-design` agent with `FEATURE={FEATURE}` plus the clarified requirements. If subagents are not available, follow `.github/agents/tf-policy-design.agent.md` yourself.
6. **Check the design**: confirm `specs/{FEATURE}/policy-design.md` exists with all 7 headings, `## 1. Purpose & Requirements` to `## 7. Open Questions`, and that every enforcement level is `advisory` or `mandatory`.
7. **Approval (one gate)**: show a short summary: number of policies, enforcement levels, number of test cases (pass and fail per policy), checklist items. Ask: approve, or request changes. Repeat until approved.

## Done

Tell the user: design approved at `specs/{FEATURE}/policy-design.md`. Next, run `/tf-policy-implement {FEATURE}`.
