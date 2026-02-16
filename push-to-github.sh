#!/bin/bash
# Run once after:  gh auth login
set -e
cd "$(dirname "$0")"

if ! gh auth status &>/dev/null; then
  echo "Please log in first:  gh auth login"
  exit 1
fi

REPO_NAME="${1:-swapt}"
echo "Creating GitHub repo '$REPO_NAME' and pushing..."
gh repo create "$REPO_NAME" --private --source=. --remote=origin --push
echo "Done. Repo: $(gh repo view --json url -q .url)"
