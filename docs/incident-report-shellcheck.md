# Incident report
## Error log 
Run ./scripts/build.sh
==> Checking the scripts

In scripts/provision-app-service.sh line 64:
  --output tsv 
  ^------^ SC2215 (warning): This flag is used as a command name. Bad line break or missing [ .. ]?

For more information:
  https://www.shellcheck.net/wiki/SC2215 -- This flag is used as a command na...
Error: Process completed with exit code 1.

## Timeline

- **[date/time, fill in]**: Change that introduced the problem: edit to `scripts/provision-app-service.sh` (commit/PR: [fill in]).
- **[date/time, fill in]**: CI run fails at the "Run ./scripts/build.sh" step, in the "Checking the scripts" stage. No deploy was attempted. No user impact, since nothing was released.
- **[time, fill in]**: Noticed, and how (e.g. failed check on the PR, notification, colleague).
- **[time, fill in]**: Mitigated, if applicable (e.g. merge blocked, change reverted).
- **[time, fill in]**: Fixed (line continuation corrected and CI green).

## Cause

**Trigger:** A broken line continuation in `scripts/provision-app-service.sh`, so the shell would read `--output tsv` on line 64 as a command name.

**What let it through:** The script was committed without running ShellCheck locally. The only protection was the CI lint step, which did its job and stopped the build. There is no pre-commit hook or editor integration to catch it earlier.

**Log line that showed it:**

```text
In scripts/provision-app-service.sh line 64:
  --output tsv
  ^------^ SC2215 (warning): This flag is used as a command name. Bad line break or missing [ .. ]?
Error: Process completed with exit code 1.
```

## What I am doing about it

- [ ] Fix the line continuation on lines 63-64 (add the missing `\` and remove any trailing whitespace). *(Status: [done/date])*
- [ ] Re-run `shellcheck scripts/*.sh` locally and confirm CI is green. *(Status: [ ])*
- [ ] Add a pre-commit hook or editor ShellCheck integration so this is caught before pushing. *(Status: [planned for date])*
- [ ] Add a trailing-whitespace check (e.g. `.editorconfig` or pre-commit `trailing-whitespace`). *(Status: [ ])*
- [ ] Test the fixed script's `az` command output format in a non-production environment. *(Status: [ ])*

## AI support

- **What I asked:** To analyse the ShellCheck/CI error log and draft the incident report.
- **What helped:** Identifying SC2215 as a broken line continuation and explaining that it would also have failed at runtime, not just in lint.
- **What it got wrong or couldn't know:** It couldn't see the script, so the exact cause (missing `\` vs trailing whitespace) is unconfirmed. Timestamps, detection and impact must be filled in manually. **[Add anything that turns out to be wrong.]**
