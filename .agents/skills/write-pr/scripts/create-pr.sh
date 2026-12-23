#!/bin/bash
set -e

TITLE="${1:?Error: PR title is required. Usage: create-pr.sh <title> <body-file> [label1,label2,...] [base]}"
BODY_FILE="${2:?Error: Body file is required. Usage: create-pr.sh <title> <body-file> [label1,label2,...] [base]}"
LABELS="${3:-}"

if [ ! -f "$BODY_FILE" ]; then
  echo "ERROR: Body file not found: $BODY_FILE" >&2
  exit 1
fi

CURRENT=$(git branch --show-current)
REPO=$(git remote get-url origin)
BASE=${4:-$(gh repo view "$REPO" --json defaultBranchRef -q .defaultBranchRef.name)}

if [ -z "$CURRENT" ] || [ -z "$BASE" ] || [ "$CURRENT" = "$BASE" ]; then
  echo "ERROR: Select a source branch and a different PR base." >&2
  exit 1
fi

ARGS=(gh pr create --repo "$REPO" --head "$CURRENT" --title "$TITLE" --body-file "$BODY_FILE" --base "$BASE")

if [ -n "$LABELS" ]; then
  IFS=',' read -ra LABEL_ARRAY <<< "$LABELS"
  for label in "${LABEL_ARRAY[@]}"; do
    trimmed=$(echo "$label" | xargs)
    [ -n "$trimmed" ] && ARGS+=(--label "$trimmed")
  done
fi

echo "Creating PR..."
echo "  Title : $TITLE"
echo "  Base  : $BASE"
[ -n "$LABELS" ] && echo "  Labels: $LABELS"
echo ""

"${ARGS[@]}"
