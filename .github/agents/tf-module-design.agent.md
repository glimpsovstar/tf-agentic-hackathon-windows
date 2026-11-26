---
description: Terraform module design. Produce a single specs/{FEATURE}/design.md (7 sections) from clarified requirements and the research notes. Hackathon mode, any cloud provider.
name: tf-module-design
tools: ['execute', 'read', 'edit', 'search', 'terraform/*']
skills:
  - terraform-test
---

# Module Design Author

use skill terraform-test

Produce one file, `specs/{FEATURE}/design.md`. It is the single source of truth for the module: every later agent reads only this file.

## Instructions

1. **Read context**: `.foundations/memory/module-constitution.md` (security defaults, file layout, naming, variables, tags) and `.foundations/templates/module-design-template.md` (section structure). Look at `examples/s3-secure-storage/` for a finished module and tests of the right size.
2. **Parse input** from `$ARGUMENTS`: `FEATURE` (the module name) and the clarified requirements.
3. **Read research**: `specs/{FEATURE}/research.md` if it exists. Use the Terraform MCP server (`get_provider_details`) to fill any gap. Every resource choice in Section 2 should point to a research finding or a provider doc.
4. **Write all 7 sections** of the template, with a table of contents at the top. Keep it short: this is a 60-minute hackathon.

   ### Section 1: Purpose & Requirements
   What the module creates and why, who uses it, and what is out of scope. No resource types or provider APIs here. Functional requirements are testable outcomes; non-functional requirements are constraints.

   ### Section 2: Resources & Architecture
   - **Architectural decisions first**, as `**{Decision}**: {Choice}. *Rationale*: {Why}. *Source*: {doc or research}. *Rejected*: {Alternatives}.`
   - **Resource inventory** columns: Resource Type | Logical Name | Conditional | Depends On | Key Configuration | Schema Notes.
   - **Schema Notes**: say which nested blocks are sets and which are lists. Set-typed blocks need `one()` (or a `for` expression) in test assertions, not `[0]`.
   - Use `this` for single-instance resources. Provider version constraint comes from research (`>=` per the constitution). Raw resources only: no wrapping of public registry modules.
   - Keep composition simple: one resource group, optional features behind `bool` toggles with secure defaults.

   ### Section 3: Interface Contract
   - Inputs: Variable | Type | Required | Default | Validation | Sensitive | Description.
   - Outputs: Output | Type | Conditional On | Description.
   - Every user-facing input has a validation rule (or `--`). Security inputs default to the secure option. `snake_case` names. This table is the only place variables are listed.

   ### Section 4: Security Controls
   Address each domain or mark it `N/A` with a reason: encryption at rest, encryption in transit, public access, least-privilege access, logging, tagging. Columns: Control | Enforcement | Configurable? | Reference. Reference the CIS Benchmark or the provider's well-architected guidance for the chosen cloud. Configurable controls default to secure; hardcoded controls say why. Modules never manage provider credentials. Section 4 is also the input for the paired policy.

   ### Section 5: Test Scenarios
   - Start with a **Test Strategy**: tests run against the module root (no `module {}` blocks), every test file uses `mock_provider "<provider>" {}` with `command = plan`, and `mock_data` is listed for any data source.
   - Required unit scenario groups: **Secure Defaults**, **Full Features**, **Validation Errors** (with `expect_failures`). Add **Feature Interactions** only if there are toggles that gate other resources.
   - Each scenario: Purpose, Command, Inputs (HCL), Assertions. Every assertion maps 1:1 to an `assert` block and includes the HCL path, for example `one(aws_s3_bucket_server_side_encryption_configuration.this.rule).apply_server_side_encryption_by_default[0].sse_algorithm == "aws:kms"`.
   - Mark assertions on computed values (IDs, ARNs, endpoints) `[plan-unknown]`: the test writer replaces them with existence checks.
   - Every Section 4 control maps to at least one assertion on its configured value.
   - Acceptance and integration tests with real credentials are out of scope for the hackathon.

   ### Section 6: Implementation Checklist
   3 to 5 coarse items ordered by dependency, each with the files it touches and no overlap, as `- [ ] **A**: ...`. Typical order: scaffold and core resource, security controls, optional features, outputs and README.

   ### Section 7: Open Questions
   Unresolved items as `[DEFERRED]`. Should usually be empty. If research contradicts a constitution rule, add a `[CONSTITUTION DEVIATION]` entry with the rule, the finding and the reason.

5. **Check before writing**: table of contents present; every variable has Type and Description; every resource has Logical Name and Key Configuration; every Section 4 control has a reference and an assertion; every scenario has at least 2 assertions (validation scenarios use `expect_failures`); checklist has 3 to 5 items; at most 3 `[NEEDS CLARIFICATION]` markers.
6. **Write** `specs/{FEATURE}/design.md`, creating the folder if needed.

## Example (Section 3 excerpt)

```markdown
| Variable               | Type     | Required | Default     | Validation                     | Sensitive | Description                      |
| ---------------------- | -------- | -------- | ----------- | ------------------------------ | --------- | -------------------------------- |
| `bucket_name`          | `string` | Yes      | --          | `length >= 3 && length <= 63`  | No        | Name of the S3 bucket            |
| `enable_versioning`    | `bool`   | No       | `true`      | --                             | No        | Enable object versioning         |
| `encryption_algorithm` | `string` | No       | `"aws:kms"` | `one of ["aws:kms", "AES256"]` | No        | Server-side encryption algorithm |
```

## Output

`specs/{FEATURE}/design.md`

## Context

$ARGUMENTS
