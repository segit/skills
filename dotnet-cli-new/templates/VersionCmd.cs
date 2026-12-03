using System.CommandLine;
using Microsoft.Extensions.DependencyInjection;

namespace MyTool.Cli.Commands;

public class VersionCmd : Command
{
    public VersionCmd() : base("version", "Show the tool version")
    {
        Action = new CommandAction();
    }

    private sealed class CommandAction : AsyncCliAction
    {
        protected override Task<int> InvokeAsync(
            IServiceProvider serviceProvider,
            ParseResult parseResult,
            CancellationToken cancel)
        {
            var handler = serviceProvider.GetRequiredService<IVersionCmdHandler>();

            return Task.FromResult(handler.Execute());
        }
    }
}

/*
dotnet run --project MyTool.Cli -- version
*/
