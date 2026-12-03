# .NET Framework 4.8 differences

Same packages (`System.CommandLine`, `Microsoft.Extensions.Hosting`, `Microsoft.Extensions.Http`, `Microsoft.Extensions.Options.DataAnnotations`) work on net48 from NuGet.

```xml
<TargetFramework>net48</TargetFramework>
<Nullable>enable</Nullable>
<LangVersion>8.0</LangVersion>
<!-- no ImplicitUsings: add System, System.Threading, System.Threading.Tasks, System.CommandLine explicitly -->
```

`Program.cs`:

```csharp
internal class Program
{
    private static async Task<int> Main(string[] args)
    {
        HostComposer.Arguments = args;
        var rootCommand = CommandComposer.CreateCommand();
        return await rootCommand.Parse(args).InvokeAsync();
    }
}
```

`CommandComposer.cs`:

```csharp
namespace MyTool.Cli
{
    internal class CommandComposer
    {
        internal static RootCommand CreateCommand() =>
            new RootCommand("MyTool - description")
            {
                new VersionCmd(),
                new ShowCmd { new ShowPatientInfoCmd() }
            };
    }
}
```

In `AsyncCliAction`, use `object[]` for the resolved args array, `MethodInfo` with no nullable annotation, and block-scoped namespaces. Otherwise the code is identical to `templates/AsyncCliAction.cs`.

Shared symbols:

```csharp
public static class CommonOptions
{
    public static readonly Option<string> OutputFormatOption = new Option<string>("--format", "-f")
    {
        Description = "Output format (json or text)",
        DefaultValueFactory = _ => "json"
    };
}
```

Reuse them as `Add(CommonOptions.OutputFormatOption)` and pass them to the `CommandAction` constructor.
