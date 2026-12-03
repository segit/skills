using System.CommandLine;
using System.CommandLine.Invocation;
using System.Reflection;
using Microsoft.Extensions.DependencyInjection;

namespace MyTool.Cli.Commands;

public abstract class AsyncCliAction : AsynchronousCommandLineAction
{
    public override Task<int> InvokeAsync(ParseResult parseResult, CancellationToken cancel = default)
    {
        var host = HostComposer.CreateHost();
        var serviceProvider = host.Services;

        var customInvokeMethod = FindCustomInvokeAsyncMethod();
        if (customInvokeMethod != null)
        {
            var parameters = customInvokeMethod.GetParameters();
            var args = new object?[parameters.Length];
            for (int i = 0; i < parameters.Length; i++)
            {
                var paramType = parameters[i].ParameterType;
                if (paramType == typeof(ParseResult)) args[i] = parseResult;
                else if (paramType == typeof(IServiceProvider)) args[i] = serviceProvider;
                else if (paramType == typeof(CancellationToken)) args[i] = cancel;
                else args[i] = serviceProvider.GetRequiredService(paramType);
            }

            var result = customInvokeMethod.Invoke(this, args);
            return result as Task<int> ?? Task.FromResult(0);
        }

        return InvokeAsync(serviceProvider, parseResult, cancel);
    }

    /// Finds an InvokeAsync overload with at least one parameter other than
    /// ParseResult, IServiceProvider or CancellationToken (resolved from DI).
    private MethodInfo? FindCustomInvokeAsyncMethod()
    {
        var methods = GetType().GetMethods(
            BindingFlags.NonPublic | BindingFlags.Public | BindingFlags.Instance);

        foreach (var method in methods)
        {
            if (method.Name != "InvokeAsync" || method.ReturnType != typeof(Task<int>))
                continue;

            var parameters = method.GetParameters();
            if (parameters.Length == 0)
                continue;

            var hasCustomParameter = parameters.Any(p =>
                p.ParameterType != typeof(ParseResult) &&
                p.ParameterType != typeof(IServiceProvider) &&
                p.ParameterType != typeof(CancellationToken));

            if (hasCustomParameter)
                return method;
        }

        return null;
    }

    protected virtual Task<int> InvokeAsync(
        IServiceProvider serviceProvider,
        ParseResult parseResult,
        CancellationToken cancellationToken)
    {
        throw new NotImplementedException(
            "Override InvokeAsync(IServiceProvider, ParseResult, CancellationToken) " +
            "or declare an InvokeAsync overload with DI parameters.");
    }
}
