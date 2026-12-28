#!/bin/bash
# Run in the project root, with GitHub CLI authenticated as ai-pavel.
set -euo pipefail
cd "$(dirname "$0")/.."
repo=ai-pavel/pazaak-v2
site=https://ai-pavel.github.io/pazaak-v2/
description=$(cat .github/description.txt)
account=$(gh api user --jq .login)
[[ "$account" == ai-pavel ]] || { echo "Expected ai-pavel, got $account" >&2; exit 1; }
if [[ ! -e .git ]]; then
  git init -b main
fi
if ! git rev-parse --verify HEAD >/dev/null 2>&1; then
  if [[ -f pazaak-v2.bundle ]]; then
    git fetch ./pazaak-v2.bundle main
    git read-tree FETCH_HEAD
    git diff --quiet || { echo 'Working files differ from the bundle. Review them before committing.' >&2; exit 1; }
  else
    git add .github .gitignore .gitattributes README.md Makefile Pazaak-Terminal.command \
      assets docs native recovery scripts web v2 mus_a_503.mp3 index.html pazaak-v1 \
      manifest.webmanifest sw.js icon-{180,192,512}.png
  fi
  git commit -m "Bring Pazaak to macOS and the web with two playable editions"
fi
[[ "$(git branch --show-current)" == main ]] || { echo 'Expected main.'; exit 1; }
if [[ -n "$(git status --porcelain --untracked-files=no)" ]]; then
  echo 'Tracked changes detected. Review and commit them before publishing.' >&2
  exit 1
fi
if git remote get-url origin >/dev/null 2>&1; then
  case "$(git remote get-url origin)" in
    "git@github.com:$repo.git"|"https://github.com/$repo.git"|"https://github.com/$repo") ;;
    *) echo 'Unexpected origin. Stopping.' >&2; exit 1;;
  esac
else
  git remote add origin "git@github.com:$repo.git"
fi
if ! gh repo view "$repo" --json name >/dev/null 2>&1; then
  gh repo create "$repo" --public --description "$description" --homepage "$site"
fi
# Never replace an existing unrelated main branch.
git push -u origin main
gh repo edit "$repo" --description "$description" --homepage "$site"
if kind=$(gh api "repos/$repo/pages" --jq .build_type 2>/dev/null); then
  if [[ "$kind" != workflow ]]; then
    gh api -X PUT "repos/$repo/pages" -f build_type=workflow
  fi
else
  gh api -X POST "repos/$repo/pages" -f build_type=workflow --silent
fi
# The first push may have triggered a run before Pages was enabled.
sha=$(git rev-parse HEAD)
gh workflow run pages.yml --repo "$repo" --ref main
for i in {1..30}; do
  id=$(gh run list -R "$repo" --workflow pages.yml --commit "$sha" --event workflow_dispatch --limit 1 --json databaseId --jq '.[0].databaseId // empty')
  [[ -n "$id" ]] && break
  sleep 3
done
[[ -n "$id" ]] || { echo 'Pages run not yet visible. Check GitHub Actions.' >&2; exit 1; }
gh run watch "$id" --repo "$repo" --exit-status
for path in '' pazaak-v1/ assets/social-preview.jpg; do
  curl --retry 4 --retry-all-errors -fsSL "$site$path" -o /dev/null
done
python3 scripts/profile.py --apply
echo "Published $site"
echo "Repository social preview: upload assets/social-preview.jpg at https://github.com/$repo/settings"
