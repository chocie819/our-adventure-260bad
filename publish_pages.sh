#!/usr/bin/env bash
# Publish our-adventure.html to GitHub Pages and print the tappable link.
# Requires: you have already run `gh auth login`.
set -e
export PATH="$HOME/.local/bin:$PATH"
cd "$(dirname "$0")"

REPO="$(cat /tmp/adventure_repo_name 2>/dev/null || echo our-adventure)"

echo ">> Verifying GitHub auth…"
gh auth status >/dev/null
USER=$(gh api user -q .login)

# create the public repo and push
if ! gh repo view "$USER/$REPO" >/dev/null 2>&1; then
  echo ">> Creating public repo $REPO and pushing…"
  gh repo create "$REPO" --public --source=. --remote=origin --push
else
  echo ">> Repo exists; pushing latest…"
  git push -u origin HEAD 2>/dev/null || true
fi

echo ">> Enabling GitHub Pages (main branch, root)…"
gh api -X POST "repos/$USER/$REPO/pages" \
  -f "source[branch]=main" -f "source[path]=/" >/dev/null 2>&1 \
  || gh api -X PUT "repos/$USER/$REPO/pages" \
       -f "source[branch]=main" -f "source[path]=/" >/dev/null 2>&1 \
  || echo "   (Pages may already be enabled)"

echo
echo ">> Repo:  https://github.com/$USER/$REPO"
echo ">> Your shareable link (live in ~1 minute):"
echo "   https://$USER.github.io/$REPO/"
