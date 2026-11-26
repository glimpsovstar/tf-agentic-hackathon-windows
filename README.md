# Terraform agentic hackathon kit (Windows)

This hackathon kit is delivered with guided enablement from HashiCorp.

Based on HashiCorp's Terraform agentic workflows template.

In about 60 minutes, your team uses GitHub Copilot agent mode in VS Code to write a Terraform module and a matching Terraform Policy, as a pair, for any cloud. Everything is tested on your laptop: `terraform test` with mock providers and `tfpolicy test`. No cloud credentials and no HCP Terraform organisation are needed.

## How it works

Four Copilot skills drive a short spec-driven flow: clarify, design, one human approval, tests first, then code, then one validation pass.

```mermaid
flowchart LR
  A["/tf-module-plan"] --> B["specs/name/design.md<br/>you approve"]
  B --> C["/tf-module-implement"]
  C --> D["modules/name/<br/>terraform test passes"]
  D --> E["/tf-policy-plan"]
  E --> F["specs/name/policy-design.md<br/>you approve"]
  F --> G["/tf-policy-implement"]
  G --> H["modules/name/policy/<br/>tfpolicy test passes"]
```

| Step | Command | Output | Time |
| --- | --- | --- | --- |
| 1 | `/tf-module-plan <name> <provider> <description>` | `specs/<name>/design.md` | about 10 min |
| 2 | `/tf-module-implement <name>` | `modules/<name>/` with `tests/` | about 5 to 10 min |
| 3 | `/tf-policy-plan <name> <provider>` | `specs/<name>/policy-design.md` | about 10 min |
| 4 | `/tf-policy-implement <name>` | `modules/<name>/policy/policies/` and `policy/tests/` | about 10 min |

## Prerequisites

| Tool | Version | Why |
| --- | --- | --- |
| [Terraform](https://developer.hashicorp.com/terraform/install) | 1.14 or later | `terraform test` with mock providers |
| [tfpolicy](https://releases.hashicorp.com/tfpolicy/0.5.0/) | 0.5.0 | `tfpolicy validate` and `tfpolicy test` |
| [terraform-mcp-server](https://releases.hashicorp.com/terraform-mcp-server/) | 1.4.x | Live provider docs for Copilot (recommended) |
| VS Code with GitHub Copilot Chat | current | Agent mode, skills, custom agents and MCP |
| Git Bash (Windows) or any bash | any | Runs the environment check |

Each HashiCorp tool is a single binary in a zip. Put the binaries in a folder on your `PATH`; no admin rights are needed. `tfpolicy validate` downloads provider schemas from the Terraform registry, so it needs internet access.

## Windows setup (no admin rights)

1. **Git for Windows** gives you Git Bash. Open **Git Bash** for every command in this README.
2. **Tools in your user folder.** Download the Windows amd64 zip of each tool, then unzip the `.exe` into `%USERPROFILE%\bin` (create the folder if needed):
   - Terraform: <https://developer.hashicorp.com/terraform/install>
   - tfpolicy 0.5.0: <https://releases.hashicorp.com/tfpolicy/0.5.0/tfpolicy_0.5.0_windows_amd64.zip>
   - terraform-mcp-server: <https://releases.hashicorp.com/terraform-mcp-server/>
3. **Add the folder to your PATH, for your account only:** Start menu, search **Edit environment variables for your account**, select **Path**, **Edit**, **New**, enter `%USERPROFILE%\bin`, then **OK**. Close and reopen VS Code and Git Bash.
4. **Check** in Git Bash: `terraform version`, `tfpolicy version` (shows `0.5.0`), `terraform-mcp-server --version`.
5. **VS Code:** this repo sets Git Bash as the default terminal (`.vscode/settings.json`), so Copilot runs its commands in bash. If VS Code cannot find Git Bash, set **Terminal > Integrated > Default Profile: Windows** to **Git Bash** yourself.

## Quick start

1. In Git Bash, clone this repo and open it in VS Code:

   ```bash
   git clone https://github.com/glimpsovstar/tf-agentic-hackathon-windows.git
   code tf-agentic-hackathon-windows
   ```

   When VS Code asks whether you trust the authors of the files in this folder, click **Trust Folder & Continue**. Copilot agent mode, skills and MCP servers only work in a trusted folder.

2. Check your tools (Git Bash on Windows):

   ```bash
   bash .foundations/scripts/bash/validate-env.sh
   ```

   Terraform and tfpolicy are required. git, tflint, terraform-mcp-server and `TFE_TOKEN` are warnings only.
3. Start the MCP server: Copilot reads `.mcp.json` at the repo root, which runs `terraform-mcp-server stdio --toolsets=registry`. Open the Command Palette, run **MCP: List Servers**, select **terraform** and start it. Its log may show an error about `credentials.tfrc.json`: that is expected without an HCP Terraform token, and the registry tools still work.
4. Open Copilot Chat, pick **Agent** mode, and run:

   ```text
   /tf-module-plan azure-storage-account azurerm Storage account with secure defaults
   ```

   Pick the strongest model in the model picker (Claude Sonnet works well; a new chat may start on a smaller model). Answer the clarifying questions, review the design, and approve it. Copilot asks before it runs terminal commands; `.vscode/settings.json` auto-approves only `pwd`, `terraform version`, `tfpolicy version` and `terraform fmt` in the current folder. Everything else asks, including `terraform init`, `validate` and `test`, which run provider code, so read each command before you click **Allow**. Then run `/tf-module-implement`, `/tf-policy-plan` and `/tf-policy-implement` with the same name.

## If Copilot stops making progress

Times above include answering questions and reading the designs. Measured in a test run with Claude Sonnet: about 40 minutes of work for a module and its policy.

In the same run, one agent hand-off hung after its files were written. If a step shows no new output for 5 minutes:

1. Click **Stop** in Copilot Chat.
2. Check what was written: `ls modules/<name>` (or `specs/<name>`).
3. Ask Copilot: "Continue `/tf-module-implement <name>` from the files already written. Run terraform test and fix what fails."

## Worked example

`examples/s3-secure-storage/` is a finished pair to copy patterns from: an S3 module with secure defaults, `tests/` using `mock_provider "aws"`, and `policy/` with a tfpolicy 0.5.0 policy and its tests. Its README explains each choice.

## Run the tests yourself

```bash
# Module (from the module folder)
cd modules/<name>        # or examples/s3-secure-storage
terraform init -backend=false
terraform test

# Policy (from the policy folder)
cd policy
tfpolicy validate --policies=policies
tfpolicy test --policies=policies --tests=tests
```

## What is in the repo

```text
.github/skills/      tf-module-plan, tf-module-implement, tf-policy-plan, tf-policy-implement,
                     plus reference skills: terraform-test, terraform-style-guide, tf-policy
.github/agents/      design, test-writer, developer and validator agents for modules and policies
.foundations/        module and policy constitutions, design templates, validate-env.sh
.mcp.json            Terraform MCP server (native binary, stdio)
.vscode/settings.json  Git Bash as the default terminal, read-only command auto-approve
examples/            the worked example
```

The constitutions in `.foundations/memory/` are the non-negotiable rules for generated code. Section 0 of each lists what hackathon mode relaxes.

## HCP Terraform (optional stretch goal)

Not needed on the day. You already have your own project in the workshop organisation from the morning. If you finish early, push your module to a Git repo and connect it to a workspace in that project, or add your `policy/policies` folder as a policy set scoped to your project. Never choose "Policies enforced globally".

## Licence

Apache 2.0, see [LICENSE](LICENSE). Based on HashiCorp's Terraform agentic workflows template.
