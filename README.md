# segit skills

## Install

```
npx skills add segit/skills --skill chrome-cdp -g --agent claude-code
npx skills add segit/skills --skill chrome-cdp -g --agent codex

npx skills add segit/skills --skill dotnet-cli-new -g --agent claude-code
npx skills add segit/skills --skill dotnet-cli-new -g --agent codex
```

## Update

Update all installed skills to the latest version:

```
npx skills update
```

Or re-run the install command for a single skill, which overwrites the installed copy:

```
npx skills add segit/skills --skill dotnet-cli-new -g --agent claude-code
```

List what is installed:

```
npx skills list -g
```

Restart the agent session after updating so it reloads the skill.

## Free to use

These skills are completely free. Use them, copy them, modify them, and share them for any purpose, personal or commercial, with no fees and no strings attached.

## License

Released under the [MIT License](LICENSE).
