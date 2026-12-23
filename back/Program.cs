using Dapper;
using Npgsql;
using System.Text;
using System.Text.Encodings.Web;
using System.Text.Json;
using System.Text.Unicode;

// return 0 - Проблем нет
// return 1 - "Логин или пароль не заполнены"
// return 2 - "Неверный логин или пароль"
// return 3 - "Профиль студента не найден"

public static class Backend {
    public static async Task<int> Main(string[] args) {
        return await SignInAsync("Ivan_pv41", "Kd92mZqA");
    }
    private static string DataJsonPath() {
        string releaseDataDir = Path.GetFullPath(Path.Combine(AppDomain.CurrentDomain.BaseDirectory, "..", "data"));

        if (Directory.Exists(releaseDataDir))
            return Path.Combine(releaseDataDir, "data.json");
        else
            return Path.GetFullPath(Path.Combine(AppDomain.CurrentDomain.BaseDirectory,
            "..", "..", "..", "..", "front", "data", "data.json"));
    }
        
    private static async Task WriteStudentDataAsync(StudentInfo info)
    {
        var options = new JsonSerializerOptions {
            WriteIndented = true,
            DefaultIgnoreCondition = System.Text.Json.Serialization.JsonIgnoreCondition.WhenWritingNull,
            Encoder = JavaScriptEncoder.Create(UnicodeRanges.BasicLatin, UnicodeRanges.Cyrillic)
        };
        string json = JsonSerializer.Serialize(info, options);

        string path = DataJsonPath();
        await File.WriteAllTextAsync(path, json, new UTF8Encoding(false));
    }
    public static async Task<int> SignInAsync(string login, string password)
    {
        login = (login ?? "").Trim();

        if (login.Length == 0 || string.IsNullOrEmpty(password))
            return 1; //"Логин или пароль не заполнены"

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
            return 2; //"Неверный логин или пароль"

        if (row.name is null)
            return 3; //"Профиль студента не найден"

        await WriteStudentDataAsync(row);
        return 0;
    }
    //public static async Task<bool> WarmUpAsync() {
    //    try
    //    {
    //        await using var db = new NpgsqlConnection(Config.connectionString);
    //        var result = await db.QueryFirstOrDefaultAsync<int>("SELECT 1", commandTimeout: 5);
    //        return result == 1;
    //    }
    //    catch (Exception)
    //    {
    //        return false;
    //    }
    //}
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