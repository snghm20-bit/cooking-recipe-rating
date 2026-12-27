using System;
using System.Configuration;
using System.Data;
using System.Data.SqlClient;

// Data access layer. All queries are parameterized (@p0, @p1, ...).
public static class Db
{
    static SqlCommand Command(SqlConnection c, string sql, object[] args)
    {
        var cmd = new SqlCommand(sql, c);
        for (int i = 0; i < args.Length; i++) cmd.Parameters.AddWithValue("@p" + i, args[i] ?? DBNull.Value);
        return cmd;
    }
    static SqlConnection Open()
    {
        var c = new SqlConnection(ConfigurationManager.ConnectionStrings["Db"].ConnectionString);
        c.Open();
        return c;
    }
    public static DataTable Query(string sql, params object[] args)
    {
        using (var c = Open())
        using (var a = new SqlDataAdapter(Command(c, sql, args)))
        { var t = new DataTable(); a.Fill(t); return t; }
    }
    public static int Execute(string sql, params object[] args)
    {
        using (var c = Open()) return Command(c, sql, args).ExecuteNonQuery();
    }
}
