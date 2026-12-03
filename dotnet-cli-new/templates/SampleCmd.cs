using System.CommandLine;
using Microsoft.Extensions.DependencyInjection;

namespace MyTool.Cli.Commands;

public class SampleCmd : Command
{
    public SampleCmd() : base("sample", "Describe what the command does")
    {
        var filePathArgument = new Argument<string>("file-path")
        {
            Description = "Path to the input file"
        };

        var formatOption = new Option<string>("--format", "-f")
        {
            Description = "Output format (json or text)",
            DefaultValueFactory = _ => "json"
        };

        var outputOption = new Option<string?>("--output", "-o")
        {
            Description = "Output file path (optional, defaults to console)"
        };

        Add(filePathArgument);
        Add(formatOption);
        Add(outputOption);

        Action = new CommandAction(filePathArgument, formatOption, outputOption);
    }

    private sealed class CommandAction(
        Argument<string> filePathArgument,
        Option<string> formatOption,
        Option<string?> outputOption) : AsyncCliAction
    {
        protected override Task<int> InvokeAsync(
            IServiceProvider serviceProvider,
            ParseResult parseResult,
            CancellationToken cancel)
        {
            var filePath = parseResult.GetValue(filePathArgument)!;
            var format = parseResult.GetValue(formatOption)!;
            var output = parseResult.GetValue(outputOption);

            var handler = serviceProvider.GetRequiredService<ISampleCmdHandler>();

            return Task.FromResult(handler.Execute(filePath, format, output));
        }
    }
}

/*
dotnet run --project MyTool.Cli -- sample --help
dotnet run --project MyTool.Cli -- sample path/to/file
dotnet run --project MyTool.Cli -- sample path/to/file -f text -o out.txt
*/
