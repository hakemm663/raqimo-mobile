# Branch protection: `main` and `development`

This is a GitHub setting, not code. The owner applies it; this file says what it should be.

- **`development`**: feature branches merge here through a PR. A merge sends a build to the testers.
- **`main`**: production. Only a PR from `development`.

Require **one** check, `ci-passed`: it waits for every other job of `ci.yml`, so adding a job
never needs a settings change. It shows in the list after the workflow ran once.

```bash
for branch in main development; do
gh api -X PUT "repos/hakemm663/raqimo-mobile/branches/$branch/protection" --input - <<'JSON'
{
  "required_status_checks": { "strict": true, "checks": [ { "context": "ci-passed" } ] },
  "enforce_admins": false,
  "required_pull_request_reviews": { "required_approving_review_count": 0 },
  "required_conversation_resolution": true,
  "allow_force_pushes": false,
  "allow_deletions": false,
  "restrictions": null
}
JSON
done
```
