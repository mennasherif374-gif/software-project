using System.Security.Cryptography;

namespace Daleel.Api.Services;

public static class PasswordService
{
    private const int Iterations = 100_000;
    private const int HashSize = 32;

    // Stored format: pbkdf2$salt$hash
    public static string Hash(string password)
    {
        byte[] salt = RandomNumberGenerator.GetBytes(16);
        byte[] hash = Rfc2898DeriveBytes.Pbkdf2(password, salt, Iterations, HashAlgorithmName.SHA256, HashSize);

        return "pbkdf2$" + Convert.ToHexString(salt) + "$" + Convert.ToHexString(hash);
    }

    public static bool Verify(string password, string stored)
    {
        if (string.IsNullOrEmpty(stored)) return false;

        string[] parts = stored.Split('$');
        if (parts.Length != 3 || parts[0] != "pbkdf2") return false;

        byte[] salt;
        byte[] expected;

        try
        {
            salt = Convert.FromHexString(parts[1]);
            expected = Convert.FromHexString(parts[2]);
        }
        catch (FormatException)
        {
            return false;
        }

        byte[] candidate = Rfc2898DeriveBytes.Pbkdf2(password, salt, Iterations, HashAlgorithmName.SHA256, HashSize);

        return CryptographicOperations.FixedTimeEquals(candidate, expected);
    }
}
