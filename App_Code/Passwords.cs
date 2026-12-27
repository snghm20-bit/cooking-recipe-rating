using System;
using System.Security.Cryptography;

// Salted PBKDF2 hashing (NFR-03). Stored as salt:hash.
public static class Passwords
{
    public static string Hash(string password)
    {
        using (var k = new Rfc2898DeriveBytes(password, 16, 100000))
            return Convert.ToBase64String(k.Salt) + ":" + Convert.ToBase64String(k.GetBytes(32));
    }
    public static bool Verify(string password, string stored)
    {
        var parts = stored.Split(':');
        using (var k = new Rfc2898DeriveBytes(password, Convert.FromBase64String(parts[0]), 100000))
            return Convert.ToBase64String(k.GetBytes(32)) == parts[1];
    }
}
