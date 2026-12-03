using System.Reflection;
using Microsoft.Extensions.Hosting;

namespace MyTool.Cli.Commands;

public interface IVersionCmdHandler
{
    int Execute();
}

public class VersionCmdHandler(IHostEnvironment environment) : IVersionCmdHandler
{
    public int Execute()
    {
        try
        {
            var assembly = Assembly.GetEntryAssembly() ?? typeof(VersionCmdHandler).Assembly;
            var version = assembly.GetCustomAttribute<AssemblyInformationalVersionAttribute>()?.InformationalVersion
                ?? assembly.GetName().Version?.ToString()
                ?? "(unknown)";

            Console.WriteLine($"{assembly.GetName().Name} {version}");
            Console.WriteLine($"Environment : {environment.EnvironmentName}");
            return 0;
        }
        catch (Exception ex)
        {
            Console.WriteLine($"Error: {ex.Message}");
            return 1;
        }
    }
}
