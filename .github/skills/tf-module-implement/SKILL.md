---
name: tf-module-implement
description: Hackathon mode, module workflow part 2 (Implement and Validate). From an approved specs/{name}/design.md, write terraform tests first with mock providers, build the module in modules/{name}/, then run one validation pass (fmt, validate, test).
user-invocable: true
argument-hint: "[module-name] - implement from specs/{module-name}/design.md"
---

# Module implement (hackathon mode)

Goal: a working module in `modules/{FEATURE}/` with passing `terraform test`, in about 20 minutes.

Hackathon mode rules:

- No GitHub issue, no pull request, no labels, no checkpoint commits. Committing with plain `git` is optional.
- Tests first (TDD). Tests use `mock_provider`, so no cloud credentials are needed.
- One validation pass at the end.
- The module constitution `.foundations/memory/module-constitution.md` is non-negotiable.
- Copy patterns from the worked example `examples/s3-secure-storage/`.

If subagents are not available, follow the named agent file in `.github/agents/` yourself in this chat.

## Prerequisites

1. Resolve `{FEATURE}` from `$ARGUMENTS`. If it is missing, list `specs/*/design.md` and ask.
2. Run `bash .foundations/scripts/bash/validate-env.sh --json`. Stop if `gate_passed` is `false`.
3. Confirm `specs/{FEATURE}/design.md` exists. If not, tell the user to run `/tf-module-plan` first.

## Build (TDD)

4. **Tests first**: launch the `tf-module-test-writer` agent with `FEATURE={FEATURE}`. It writes `modules/{FEATURE}/versions.tf`, `modules/{FEATURE}/variables.tf` and `modules/{FEATURE}/tests/*.tftest.hcl`. Confirm the files exist.
5. **Red baseline**: in `modules/{FEATURE}/` run `terraform init -backend=false` and `terraform validate`. Tests that reference resources not yet written will fail: that is expected. Do not fix tests to make them pass.
6. **Implement**: launch the `tf-module-developer` agent once with `FEATURE={FEATURE}` and the full list of unchecked items from design.md Section 6. It works through them in order and marks each `[x]`.
7. **Green**: run `terraform test` in `modules/{FEATURE}/`. If tests fail, decide whether the module or the test is wrong (the design is the tie-breaker), fix it, and re-run. At most 3 rounds, then show the user the remaining failures.

## Validate (one pass)

8. Launch the `tf-module-validator` agent with `FEATURE={FEATURE}`. It runs `terraform fmt -check`, `terraform validate`, `terraform test` (and `tflint` only if installed), checks the code against the design and constitution, fixes small issues, and writes `specs/{FEATURE}/validation.md`.
9. If the validator reports a failure, fix it and re-run the failing command once. Do not start another full pass.

## Done

Report in a few lines: test result (passed/total), fmt and validate result, files created, and anything skipped. Next, run `/tf-policy-plan {FEATURE}` to write the matching policy.
