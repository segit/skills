using System.CommandLine;
using MyTool.Cli;
using MyTool.Cli.Commands;

HostComposer.Arguments = args;

var rootCommand = new RootCommand("MyTool - description")
{
    new VersionCmd()
};

return await rootCommand.Parse(args).InvokeAsync();
