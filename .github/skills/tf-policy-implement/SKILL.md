---
name: tf-policy-implement
description: Hackathon mode, policy workflow part 2 (Implement and Validate) for Terraform Policy (tfpolicy 0.5.0). From an approved specs/{name}/policy-design.md, write .policytest.hcl tests first, then .policy.hcl policies, then one validation pass (tfpolicy validate and tfpolicy test).
user-invocable: true
argument-hint: "[module-name] - implement from specs/{module-name}/policy-design.md"
---

# Policy implement (hackathon mode)

Goal: a policy set in `modules/{FEATURE}/policy/` with passing `tfpolicy test`, in about 15 minutes. The engine is tfpolicy 0.5.0.

Hackathon mode rules:

- No GitHub issue, no pull request, no checkpoint commits.
- Tests first (TDD), then policies, then one validation pass.
- `.foundations/memory/policy-constitution.md` is non-negotiable. The `tf-policy` skill is the syntax reference.
- Enforcement levels: `advisory` or `mandatory` only.
- Copy patterns from `examples/s3-secure-storage/policy/`.

All tfpolicy commands below run from `modules/{FEATURE}/policy/`:

```bash
tfpolicy validate --policies=policies
tfpolicy test --policies=policies --tests=tests
```

`tfpolicy validate` downloads provider schemas for the providers declared in `policy { required_providers {...} }`, so it needs internet access to the Terraform registry.

If subagents are not available, follow the named agent file in `.github/agents/` yourself in this chat.

## Prerequisites

1. Resolve `{FEATURE}` from `$ARGUMENTS`. If it is missing, list `specs/*/policy-design.md` and ask.
2. Run `bash .foundations/scripts/bash/validate-env.sh --json` and stop if `gate_passed` is `false`. Run `tfpolicy version`.
3. Confirm `specs/{FEATURE}/policy-design.md` exists. If not, tell the user to run `/tf-policy-plan` first.

## Build (TDD)

4. **Tests first**: launch the `tf-policy-test-writer` agent with `FEATURE={FEATURE}`. It writes one `modules/{FEATURE}/policy/tests/<name>.policytest.hcl` per policy file in the design, with at least one passing and one `expect_failure = true` mock per policy. Confirm the files exist.
5. **Red baseline**: there are no policies yet, so do not run `tfpolicy test`. Move on.
6. **Implement**: launch the `tf-policy-developer` agent once with `FEATURE={FEATURE}` and the unchecked items from policy-design.md Section 6. It writes `modules/{FEATURE}/policy/policies/*.policy.hcl`, runs `tfpolicy validate` after each item, and marks each item `[x]`.
7. **Green**: run `tfpolicy test`. If a test fails, decide whether the policy or the mock is wrong (the design is the tie-breaker), fix it, and re-run. At most 3 rounds, then show the user the remaining failures. A `tfpolicy validate` failure always blocks.

## Validate (one pass)

8. Launch the `tf-policy-validator` agent with `FEATURE={FEATURE}`. It runs `tfpolicy validate` and `tfpolicy test`, checks the policies against the design and constitution, fixes small structural issues, and writes `specs/{FEATURE}/policy-validation.md`.
9. If the validator reports a failure, fix it and re-run the failing command once.

## Done

Report in a few lines: `tfpolicy validate` result, `tfpolicy test` pass count, enforcement levels used, files created. Optional stretch: run the module and policy in HCP Terraform (see the README).
