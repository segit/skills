---
name: dotnet-cli-new
description: The user's pattern for a .NET console tool command line with System.CommandLine 2.x/3.x, Microsoft.Extensions.Hosting DI and one Command class per command. Use when creating or extending a .NET CLI app, adding a command, option or argument, or when the user mentions System.CommandLine, HostComposer or AsyncCliAction. Covers modern .NET and .NET Framework 4.8.
disable-model-invocation: true
---

# .NET CLI pattern (System.CommandLine + HostComposer)

Never hand-parse `args`. Every CLI follows this structure:

| Piece | Role |
|---|---|
| `Program.cs` | Sets `HostComposer.Arguments = args`, builds a `RootCommand` of command objects, returns `await rootCommand.Parse(args).InvokeAsync()`. |
| `HostComposer` | Static class. `CreateHost()` calls `Host.CreateApplicationBuilder(Arguments)`, registers services, binds options, returns `hab.Build()`. |
| `Commands/AsyncCliAction.cs` | Abstract base derived from `AsynchronousCommandLineAction`. Builds the host, then calls the derived action with an `IServiceProvider`. Copy it unchanged. |
| `Commands/<Name>/<Name>Cmd.cs` | One `Command` subclass per command. Defines arguments and options, and nests a `private sealed class CommandAction : AsyncCliAction`. |
| `Commands/<Name>/<Name>CmdHandler.cs` | `I<Name>CmdHandler` plus implementation. Holds the actual work and returns an int exit code. Registered in `HostComposer`. |

Keep commands thin: parse values from `ParseResult`, resolve the handler, delegate to it.

## Templates

Copy and rename from [`templates/`](templates/). Replace the `MyTool` namespace.

- [`Program.cs`](templates/Program.cs)
- [`HostComposer.cs`](templates/HostComposer.cs)
- [`AsyncCliAction.cs`](templates/AsyncCliAction.cs)
- [`VersionCmd.cs`](templates/VersionCmd.cs), a minimal command without arguments
- [`VersionCmdHandler.cs`](templates/VersionCmdHandler.cs)
- [`MyTool.Cli.csproj`](templates/MyTool.Cli.csproj)

## Reference implementation

[segit/dotnet-demo](https://github.com/segit/dotnet-demo) is a complete working example (`DotnetDemo.Cli`, net11.0, System.CommandLine 3.0.0, with a `version` command and Nerdbank.GitVersioning). Check it for the current package versions and project layout.

## Adding a command

1. Create `Commands/<Name>/<Name>Cmd.cs` and `<Name>CmdHandler.cs` from the templates.
2. Register `services.AddSingleton<I<Name>CmdHandler, <Name>CmdHandler>()` in `HostComposer.CreateHost`.
3. Add `new <Name>Cmd()` to the `RootCommand` initializer in `Program.cs`.
4. Subcommands nest by collection initializer: `new ShowCmd { new ShowPatientInfoCmd() }`.

## Conventions

- System.CommandLine 2.0.x/3.0.x API: `new Argument<T>("name") { Description = ... }`, `new Option<T>("--long", "-s") { Description = ..., DefaultValueFactory = _ => ... }`, `Add(...)`, `Action = new CommandAction(...)`, `parseResult.GetValue(symbol)`.
- Pass the argument and option objects into `CommandAction` through its constructor. Read values in `InvokeAsync`, not in the constructor.
- Handlers return `0` on success and non-zero on failure. They catch exceptions and print `Error: ...`.
- Options classes are bound with `AddOptions<T>().BindConfiguration(section).ValidateDataAnnotations().ValidateOnStart()`. `appsettings.json` is copied to the output directory.
- Keep example command lines in a trailing `/* ... */` comment in the Cmd file.

## Optional: DI in the InvokeAsync signature

`AsyncCliAction` also supports a second `InvokeAsync` overload whose parameters are resolved from DI by reflection. It can mix `ParseResult`, `CancellationToken`, `IServiceProvider` and any registered service:

```csharp
protected Task<int> InvokeAsync(IVersionCmdHandler handler, ParseResult parseResult, CancellationToken cancel) { ... }
```

The overload must be declared without `override`, and the base `protected virtual` method stays unimplemented. The explicit `serviceProvider.GetRequiredService<T>()` form is the default. Use the DI-signature form only when asked.

## .NET Framework 4.8

Same pattern, with these differences (see [`net4x.md`](net4x.md)):
- `TargetFramework` net48, `LangVersion` 8.0, no `ImplicitUsings`, so write all `using` lines.
- Block-scoped namespaces, and `Program` is a class with `static async Task<int> Main`.
- Commands are composed in a `CommandComposer.CreateCommand()` that returns the `RootCommand`.
- Shared `CommonArguments` / `CommonOptions` static classes are useful for symbols reused across commands.
