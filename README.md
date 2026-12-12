# segit skills

## Install

```
npx skills add segit/skills --skill chrome-cdp -g --agent claude-code
npx skills add segit/skills --skill chrome-cdp -g --agent codex

npx skills add segit/skills --skill browse-web -g --agent claude-code
npx skills add segit/skills --skill browse-web -g --agent codex

npx skills add segit/skills --skill dotnet-cli-new -g --agent claude-code
npx skills add segit/skills --skill dotnet-cli-new -g --agent codex
```

### Single install via symlink

Instead of installing every skill twice, install once in ~/.agents and link the claude folder to it, so Claude read the same copy.

Then link `~/.claude/skills/chrome-cdp`  to `~/.agents/skills/chrome-cdp`.

Linux / macOS:

```bash
ln -s ~/.agents/skills/chrome-cdp ~/.claude/skills/chrome-cdp
```

Windows (PowerShell). Creating a symlink needs Developer Mode or an elevated shell:

```pwsh
New-Item -ItemType SymbolicLink -Path "$HOME/.claude/skills/chrome-cdp" -Target "$HOME/.agents/skills/chrome-cdp"
```

Without Developer Mode or admin rights, use a junction instead (no elevation needed):

```pwsh
New-Item -ItemType Junction -Path "$HOME/.claude/skills/chrome-cdp" -Target "$HOME/.agents/skills/chrome-cdp"
```

## Update

Update all installed skills to the latest version:

```bash
npx skills update
```

Or re-run the install command for a single skill, which overwrites the installed copy:

```bash
npx skills add segit/skills --skill dotnet-cli-new -g --agent claude-code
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
