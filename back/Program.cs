using Dapper;
using Npgsql;
using System.Data;
using System.Text.Json;

class Backend {
    static public bool SignIn(string login, string password)
    {
        using IDbConnection db = new NpgsqlConnection(Config.connectionString);

        login = login.TrimEnd();
        password = password.TrimEnd();

        Account? account = db.QueryFirstOrDefault<Account>(
           "SELECT id FROM accounts " +
           "WHERE login = @login AND password = @password",
           new { login = login, password = password });

        if (account == null) return false;

        GetAccountInfo(account);

        return true;
    }
    static public void GetAccountInfo(Account account) {
        using IDbConnection db = new NpgsqlConnection(Config.connectionString);

        Student_Info student_Info = db.QueryFirstOrDefault<Student_Info>(
             "SELECT name, easy_completed_tasks, medium_completed_tasks, " +
             "hard_completed_tasks, score_percent " +
             "FROM student_info " +
             "WHERE id_account = @id_account",
             new { id_account = account.id });

        var options = new JsonSerializerOptions { WriteIndented = true };
        string json = JsonSerializer.Serialize(student_Info, options);

        string path = Path.GetFullPath(Path.Combine(AppDomain.CurrentDomain.BaseDirectory, "..", "..", "..", "..", "front", "data", "data.json"));        
        File.WriteAllText(path, json);
    }
    static public async Task<bool> WarmUpAsync() {
        try
        {
            await using var db = new NpgsqlConnection(Config.connectionString);

            var result = await db.QueryFirstOrDefaultAsync<int>(
                "SELECT 1",
                commandTimeout: 5
            );

            return result == 1;
        }
        catch (Exception)
        {
            return false;
        }
    }
}

class Account { 
    public int id { get; set; }
}
class Student_Info { 
    public string name { get; set; }
    public short easy_completed_tasks { get; set; }
    public short medium_completed_tasks { get; set; }
    public short hard_completed_tasks { get; set; }
    public short score_percent { get; set; }
}