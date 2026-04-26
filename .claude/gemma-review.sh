#!/usr/bin/env bash
# Reads PostToolUse JSON from stdin, extracts changed content, sends to Gemma

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
LOG_FILE="$SCRIPT_DIR/gemma-review.log"

INPUT=$(cat)

TOOL=$(echo "$INPUT" | python3 -c "import sys,json; d=json.load(sys.stdin); print(d.get('tool_name',''))")

if [[ "$TOOL" != "Edit" && "$TOOL" != "Write" && "$TOOL" != "NotebookEdit" ]]; then
  exit 0
fi

FILE=$(echo "$INPUT" | python3 -c "import sys,json; d=json.load(sys.stdin); inp=d.get('tool_input',{});
print(inp.get('file_path', inp.get('notebook_path','unknown')))" 2>/dev/null)

CONTENT=$(echo "$INPUT" | python3 -c "
import sys, json
d = json.load(sys.stdin)
inp = d.get('tool_input', {})
# For Edit: show old + new strings; for Write: show content
if 'new_string' in inp:
    print('CHANGE in:', inp.get('file_path',''))
    print('--- REMOVED ---')
    print(inp.get('old_string','(new content)'))
    print('--- ADDED ---')
    print(inp.get('new_string',''))
elif 'content' in inp:
    print('NEW FILE:', inp.get('file_path',''))
    print(inp.get('content',''))
" 2>/dev/null)

if [[ -z "$CONTENT" ]]; then
  exit 0
fi

PROMPT="You are a senior code reviewer. Review the following code change for bugs, security issues, logic errors, and
missed edge cases. Be concise — flag real problems only, skip stylistic nitpicks.

$CONTENT

Respond in this format:
ISSUES: (list any real problems, or 'None')
SUGGESTIONS: (optional improvements, or 'None')"

TIMESTAMP=$(date '+%Y-%m-%d %H:%M:%S')
HEADER="
=== Gemma Code Review: $FILE === [$TIMESTAMP]"

REVIEW=$(echo "$PROMPT" | ollama run gemma3 2>/dev/null || echo "[Gemma unavailable — is ollama running?]")

OUTPUT="$HEADER
$REVIEW
==================================="

echo "$OUTPUT"
echo "$OUTPUT" >> "$LOG_FILE"
