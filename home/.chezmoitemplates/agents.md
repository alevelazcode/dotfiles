# Global agent instructions (Claude Code + Codex; source: ~/dotfiles/home/.chezmoitemplates/agents.md)

## Environment
- WSL2 Ubuntu or macOS. Tools are on PATH (CLIs: Homebrew on macOS, mise on Linux; runtimes: mise);
  a repo's mise.toml/.nvmrc pins its runtimes.
- Use the repo's package manager (lockfile), its `just` recipes and its own AGENTS.md/CLAUDE.md first.
- Don't install dependencies that need private registry tokens (.npmrc) without asking.

## Prefer CLIs over web pages/MCP, and ask them for the minimum
- GitHub `gh`: `gh pr view N --json title,body,files`, `gh run view ID --log-failed`.
- GitLab `glab` (babio): `glab mr view N -F json --jq '.title,.description'`, `glab ci status`, `glab ci trace JOB`.
- Jira `acli`: `acli jira workitem view KEY --fields summary,status,description --json`,
  `acli jira workitem search --jql '...' --fields key,summary,status --limit 20 --json`.
- Azure DevOps (emergencias): `az repos pr show --id N --query '{t:title,d:description}' -o json`,
  `az pipelines runs list --top 5 -o table`.
- AWS (IHSA): always `--query ... --output text|json`; never dump whole resources.
- Secrets: `op run`/`op read op://...`; never print, log or commit secret values.
- DigitalOcean `doctl`: `doctl apps list -o json`, `doctl compute droplet list --format Name,PublicIPv4`.
- Also available: stripe, sentry-cli, mongosh, eas, slack (Slack apps), gitleaks, trivy, terraform, docker.

## Reading code cheaply
- Search with `rg` / `fd`; structural search and codemods with `ast-grep` (not `sg`: Linux has /usr/bin/sg).
- `jq` / `yq` to pick fields instead of reading whole JSON/YAML files.
- `git diff --stat` and `git log --oneline -n 20` before full diffs/logs; bound long output (`| head`, `--limit`).
- Shell output goes through rtk (hook) and is already compressed; `rtk bypass <cmd>` runs one command unfiltered.

## Mobile (React Native / Expo)
- The Android emulator runs on Windows; WSL's `adb`/`emulator` wrap the Windows binaries (one adb server).
  Start it with `emulator -avd Pixel_9_API_36 -no-snapshot-load &`, check `adb devices`.
- E2E: `maestro test <flow.yaml>` (IHSA app: `.maestro/`, see its README/run-e2e.sh).
