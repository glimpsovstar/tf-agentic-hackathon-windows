#!/usr/bin/env bash
#
# validate-env.sh: hackathon environment check.
#
# Runs on macOS, Linux and Git Bash on Windows. Uses only POSIX tools
# (command, sed, grep -E, head). No jq, no curl, no GNU-only flags.
#
# GATE checks (a failure blocks the workflow):
#   TERRAFORM   terraform on PATH, version >= 1.14
#   TFPOLICY    tfpolicy on PATH (warns if it is not 0.5.x)
#
# WARN checks (a failure only lowers capability):
#   GIT                   git on PATH
#   TFLINT                tflint on PATH (optional lint step)
#   TERRAFORM_MCP_SERVER  terraform-mcp-server on PATH (registry lookups in Copilot)
#   TFE_TOKEN             set (only needed for the optional HCP Terraform stretch goal)
#
# Usage: validate-env.sh [--json] [--help]
#
# Exit codes:
#   0  all checks passed
#   1  one or more GATE checks failed: stop
#   2  GATE checks passed, one or more WARN checks failed

set -u

JSON_MODE=false
for arg in "$@"; do
  case "$arg" in
    --json) JSON_MODE=true ;;
    --help|-h)
      sed -n '2,24p' "$0" | sed 's/^# \{0,1\}//'
      exit 0
      ;;
    *)
      echo "ERROR: unknown option '$arg'. Use --help." >&2
      exit 1
      ;;
  esac
done

# Stop terraform from calling home during "terraform version".
export CHECKPOINT_DISABLE=1

names=()
severities=()
passed=()
details=()

add_check() {
  names+=("$1")
  severities+=("$2")
  passed+=("$3")
  # Keep details JSON-safe: drop double quotes and backslashes.
  details+=("$(printf '%s' "$4" | sed 's/["\\]//g')")
}

# Print the first x.y.z found in the input.
first_semver() {
  grep -oE '[0-9]+\.[0-9]+\.[0-9]+' | head -n 1
}

# version_ge A B: true when A >= B (both x.y.z).
version_ge() {
  a_major=$(echo "$1" | cut -d. -f1); a_minor=$(echo "$1" | cut -d. -f2); a_patch=$(echo "$1" | cut -d. -f3)
  b_major=$(echo "$2" | cut -d. -f1); b_minor=$(echo "$2" | cut -d. -f2); b_patch=$(echo "$2" | cut -d. -f3)
  [ "$a_major" -gt "$b_major" ] && return 0
  [ "$a_major" -lt "$b_major" ] && return 1
  [ "$a_minor" -gt "$b_minor" ] && return 0
  [ "$a_minor" -lt "$b_minor" ] && return 1
  [ "$a_patch" -ge "$b_patch" ]
}

# ---- GATE: terraform >= 1.14 -------------------------------------------------
TF_MIN="1.14.0"
if command -v terraform >/dev/null 2>&1; then
  tf_ver=$(terraform version 2>/dev/null | head -n 1 | first_semver)
  if [ -z "$tf_ver" ]; then
    add_check "TERRAFORM" "GATE" "false" "terraform found but its version could not be read"
  elif version_ge "$tf_ver" "$TF_MIN"; then
    add_check "TERRAFORM" "GATE" "true" "terraform $tf_ver"
  else
    add_check "TERRAFORM" "GATE" "false" "terraform $tf_ver is older than $TF_MIN. Install 1.14 or later from https://developer.hashicorp.com/terraform/install"
  fi
else
  add_check "TERRAFORM" "GATE" "false" "terraform not on PATH. Install 1.14 or later from https://developer.hashicorp.com/terraform/install"
fi

# ---- GATE: tfpolicy (0.5.x expected) ----------------------------------------
TFPOLICY_WARN=""
if command -v tfpolicy >/dev/null 2>&1; then
  tp_ver=$(tfpolicy version 2>/dev/null | first_semver)
  case "$tp_ver" in
    0.5.*) add_check "TFPOLICY" "GATE" "true" "tfpolicy $tp_ver" ;;
    "")    add_check "TFPOLICY" "GATE" "true" "tfpolicy found, version unreadable (expected 0.5.x)"
           TFPOLICY_WARN="tfpolicy version unreadable, expected 0.5.x" ;;
    *)     add_check "TFPOLICY" "GATE" "true" "tfpolicy $tp_ver (this kit is tested with 0.5.0)"
           TFPOLICY_WARN="tfpolicy $tp_ver is not 0.5.x; this kit is tested with 0.5.0" ;;
  esac
else
  add_check "TFPOLICY" "GATE" "false" "tfpolicy not on PATH. Download 0.5.0 from https://releases.hashicorp.com/tfpolicy/0.5.0/"
fi
if [ -n "$TFPOLICY_WARN" ]; then
  add_check "TFPOLICY_VERSION" "WARN" "false" "$TFPOLICY_WARN"
fi

# ---- WARN checks -------------------------------------------------------------
warn_tool() {
  # warn_tool NAME binary hint
  if command -v "$2" >/dev/null 2>&1; then
    add_check "$1" "WARN" "true" "$2 found"
  else
    add_check "$1" "WARN" "false" "$2 not on PATH. $3"
  fi
}

warn_tool "GIT" "git" "Optional: used to track your changes."
warn_tool "TFLINT" "tflint" "Optional: the validation step skips linting without it."
warn_tool "TERRAFORM_MCP_SERVER" "terraform-mcp-server" "Optional but recommended: gives Copilot live provider docs. Download from https://releases.hashicorp.com/terraform-mcp-server/"

if [ -n "${TFE_TOKEN:-}" ]; then
  add_check "TFE_TOKEN" "WARN" "true" "TFE_TOKEN is set"
else
  add_check "TFE_TOKEN" "WARN" "false" "TFE_TOKEN not set. Only needed for the optional HCP Terraform stretch goal."
fi

# ---- Summarise ---------------------------------------------------------------
gate_failed=0
warn_failed=0
i=0
while [ "$i" -lt "${#names[@]}" ]; do
  if [ "${passed[$i]}" = "false" ]; then
    if [ "${severities[$i]}" = "GATE" ]; then
      gate_failed=$((gate_failed + 1))
    else
      warn_failed=$((warn_failed + 1))
    fi
  fi
  i=$((i + 1))
done

if [ "$gate_failed" -gt 0 ]; then
  gate_passed=false
  exit_code=1
elif [ "$warn_failed" -gt 0 ]; then
  gate_passed=true
  exit_code=2
else
  gate_passed=true
  exit_code=0
fi

if $JSON_MODE; then
  out=""
  i=0
  while [ "$i" -lt "${#names[@]}" ]; do
    item=$(printf '{"name":"%s","severity":"%s","passed":%s,"detail":"%s"}' \
      "${names[$i]}" "${severities[$i]}" "${passed[$i]}" "${details[$i]}")
    if [ -z "$out" ]; then out="$item"; else out="$out,$item"; fi
    i=$((i + 1))
  done
  printf '{"gate_passed":%s,"checks":[%s]}\n' "$gate_passed" "$out"
else
  echo "Environment check"
  echo "================="
  i=0
  while [ "$i" -lt "${#names[@]}" ]; do
    status="ok"
    [ "${passed[$i]}" = "false" ] && status="FAILED"
    echo "  [${severities[$i]}] ${names[$i]}: $status: ${details[$i]}"
    i=$((i + 1))
  done
  echo ""
  if [ "$gate_failed" -gt 0 ]; then
    echo "BLOCKED: $gate_failed GATE check(s) failed. Fix them before you start."
  elif [ "$warn_failed" -gt 0 ]; then
    echo "READY (with $warn_failed warning(s))."
  else
    echo "READY: all checks passed."
  fi
fi

exit "$exit_code"
