using Microsoft.Extensions.DependencyInjection;
using Microsoft.Extensions.Hosting;
using MyTool.Cli.Commands;

namespace MyTool.Cli;

public static class HostComposer
{
    public static string[] Arguments = [];

    public static IHost CreateHost()
    {
        var hab = Host.CreateApplicationBuilder(Arguments);

        hab.Services.AddSingleton<IVersionCmdHandler, VersionCmdHandler>();

        // Options bound from appsettings.json:
        // hab.Services.AddOptions<MyOptions>()
        //     .BindConfiguration(MyOptions.Section)
        //     .ValidateDataAnnotations()
        //     .ValidateOnStart();

        return hab.Build();
    }
}
