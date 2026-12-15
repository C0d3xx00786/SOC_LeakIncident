using Dapper;
using Npgsql;
using System.Data;
// 23к3к32к32к23к32к3223к23к23к2
class Backend {
    static public bool SignIn(string login, string password)
    {
        using IDbConnection db = new NpgsqlConnection(Config.connectionString);

        Account? found = db.QueryFirstOrDefault<Account>(
           "SELECT * FROM accounts " +
           "WHERE login = @login AND password = @password",
           new { login = login, password = password });

        return found != null;
    }
    static public void Main(String[] args)
    {
        while (true)
        {
            Console.Write("Введите логин: ");
            string login = Console.ReadLine().TrimEnd();


            Console.Write("Введите пароль: ");
            string password = Console.ReadLine().TrimEnd();

            if (!SignIn(login, password)) {
                Console.WriteLine("Неверныый логин или пароль");
                continue;
            }
            Console.WriteLine("Вы успешно зашли в аккаунт");
            return;
        }
    }
}

class Account { 
    public int id { get; set; }
    public string login { get; set; }
    public string password { get; set; }
    public bool is_teacher { get; set; }
}