using Dapper;
using Npgsql;
using System.Text.Json;

using System;
using System.Threading.Tasks;

class Program
{
    static async Task<int> Main(string[] args)
    {
        if (args.Length < 2)
        {
            Console.WriteLine("Не переданы логин и пароль");
            return 1;
        }

        string login = args[0];
        string password = args[1];

        var result = await Backend.SignInAsync(login, password);

        if (result.Success)
        {
            Console.WriteLine("OK");
            return 0;
        }

        Console.WriteLine(result.Error ?? "Ошибка авторизации");
        return 1;
    }
}

public class SignInResult
{
    public bool Success { get; }
    public string? Error { get; }
    SignInResult(bool success, string? error)
    {
        Success = success;
        Error = error;
    }
    public static SignInResult Ok() => new(true, null);
    public static SignInResult Fail(string error) => new(false, error);
}
public static class Backend {
    private static string DataJsonPath =>
        Path.GetFullPath(Path.Combine(AppDomain.CurrentDomain.BaseDirectory,
            "..", "..", "..", "..", "front", "data", "data.json"));
    private static async Task WriteStudentDataAsync(StudentInfo info)
    {
        var options = new JsonSerializerOptions {
            WriteIndented = true,
            DefaultIgnoreCondition = System.Text.Json.Serialization.JsonIgnoreCondition.WhenWritingNull
        };
        string json = JsonSerializer.Serialize(info, options);

        string path = DataJsonPath;
        await File.WriteAllTextAsync(path, json);
    }
    public static async Task<SignInResult> SignInAsync(string login, string password)
    {
        login = (login ?? "").Trim();

        if (login.Length == 0 || string.IsNullOrEmpty(password))
            return SignInResult.Fail("Логин или пароль не заполнены");

        await using var db = new NpgsqlConnection(Config.connectionString);

        var row = await db.QueryFirstOrDefaultAsync<StudentInfo?>(
            "SELECT a.id, " +
            "       s.name, s.easy_completed_tasks, s.medium_completed_tasks, " +
            "       s.hard_completed_tasks, s.score_percent " +
            "FROM accounts a " +
            "LEFT JOIN student_info s ON s.id_account = a.id " +
            "WHERE a.login = @login AND a.password = @password",
            new { login = login, password = password });

        if (row is null)
            return SignInResult.Fail("Неверный логин или пароль");

        if (row.name is null)
            return SignInResult.Fail("Профиль студента не найден");

        await WriteStudentDataAsync(row);
        return SignInResult.Ok();
    }
    public static async Task<bool> WarmUpAsync() {
        try
        {
            await using var db = new NpgsqlConnection(Config.connectionString);
            var result = await db.QueryFirstOrDefaultAsync<int>("SELECT 1", commandTimeout: 5);
            return result == 1;
        }
        catch (Exception)
        {
            return false;
        }
    }
}

public class StudentInfo {
    [System.Text.Json.Serialization.JsonIgnore]
    public int id {  get; set; }
    public string? name { get; set; }
    public short? easy_completed_tasks { get; set; }
    public short? medium_completed_tasks { get; set; }
    public short? hard_completed_tasks { get; set; }
    public short? score_percent { get; set; }
}