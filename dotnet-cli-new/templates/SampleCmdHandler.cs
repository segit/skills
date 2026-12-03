namespace MyTool.Cli.Commands;

public interface ISampleCmdHandler
{
    int Execute(string filePath, string format, string? output);
}

public class SampleCmdHandler : ISampleCmdHandler
{
    public int Execute(string filePath, string format, string? output)
    {
        if (!Path.IsPathRooted(filePath))
        {
            filePath = Path.GetFullPath(Path.Combine(Environment.CurrentDirectory, filePath));
        }

        if (!File.Exists(filePath))
        {
            Console.WriteLine($"Error: File not found: {filePath}");
            return 1;
        }

        try
        {
            var content = $"processed {filePath} as {format}";

            if (!string.IsNullOrEmpty(output))
            {
                File.WriteAllText(output, content);
                Console.WriteLine($"Saved to: {output}");
            }
            else
            {
                Console.WriteLine(content);
            }

            return 0;
        }
        catch (Exception ex)
        {
            Console.WriteLine($"Error: {ex.Message}");
            return 1;
        }
    }
}
