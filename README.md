# segit skills

## Install

Install all skills for Claude Code and Codex:

```bash
npx skills add segit/skills --skill '*' -g -a claude-code codex -y
```

Keep the quotes around `*` so the shell does not expand it. (`--all` is not the same: it installs into every agent the CLI supports.)

Install one skill:

```bash
npx skills add segit/skills --skill browse-web -g -a claude-code codex -y
```

Each skill is installed once, in `~/.agents/skills/<name>`, which Codex reads. `~/.claude/skills/<name>` is a link to that copy (a junction on Windows, no admin rights needed), so both agents use the same files. Add `--copy` for separate copies instead.

### Install into a git repo

To share skills with everyone who clones a repo, run the install from the repo root without `-g`:

```bash
npx skills add segit/skills --skill '*' -a claude-code codex -y
```

This writes the skills to `.agents/skills/<name>`, records them in `skills-lock.json`, and links `.claude/skills/<name>` to them.

Commit `.agents/skills/` and `skills-lock.json`, and keep the links out of git. On Windows a link is a junction with an absolute path to your own clone. On Linux and macOS it is a relative symlink, but Git for Windows checks symlinks out as text files by default. Add the links to `.gitignore`:

```gitignore
.claude/skills/browse-web
.claude/skills/chrome-cdp
.claude/skills/dotnet-cli-new
```

After cloning, each person recreates the links from the lock file:

```bash
npx skills install -a claude-code codex
```

When `.agents/skills/` is in the clone, this only makes the links and downloads nothing, so everyone uses the committed copy. A skill missing from `.agents/skills/` is downloaded from GitHub at the commit recorded in `skills-lock.json`, so everyone still gets the same version. `npx skills update -p` moves the skills and the lock file to the latest commit.

## Update

Update all installed skills to the latest version:

```bash
npx skills update
```

Or re-run the install command for a single skill, which overwrites the installed copy:

```bash
npx skills add segit/skills --skill dotnet-cli-new -g -a claude-code codex -y
```

List what is installed:

```bash
npx skills list -g
```

Restart the agent session after updating so it reloads the skill.

## Free to use

These skills are completely free. Use them, copy them, modify them, and share them for any purpose, personal or commercial, with no fees and no strings attached.

## License

Released under the [MIT License](LICENSE).
