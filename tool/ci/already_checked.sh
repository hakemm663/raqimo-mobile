#!/usr/bin/env bash
# Prints "true" when commit $1 has exactly the files of a pull request whose `ci-passed`
# check is green, so the release need not run the same checks again. Anything else, also
# an error, prints "false", and every check runs. Needs gh with GH_TOKEN; $2 is owner/repo.
set -uo pipefail
sha=$1 repo=$2

tree() { gh api "repos/$repo/commits/$1" --jq .commit.tree.sha; }

proven() {
  local head merged_tree head_tree result
  head=$(gh api "repos/$repo/commits/$sha/pulls" \
    --jq "[.[] | select(.merged_at != null and .merge_commit_sha == \"$sha\")][0].head.sha // empty") || return 1
  [ -n "$head" ] || return 1
  merged_tree=$(tree "$sha") && head_tree=$(tree "$head") || return 1
  [ -n "$merged_tree" ] && [ "$merged_tree" = "$head_tree" ] || return 1
  result=$(gh api "repos/$repo/commits/$head/check-runs?check_name=ci-passed&filter=latest" \
    --jq '[.check_runs[] | select(.app.slug == "github-actions")] | sort_by(.started_at) | last | .conclusion') || return 1
  [ "$result" = "success" ]
}

if proven 2> /dev/null; then echo true; else echo false; fi
