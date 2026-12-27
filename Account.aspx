<%@ Page Language="C#" %>
<%@ Import Namespace="System.Data.SqlClient" %>
<script runat="server">
    void Register(object s, EventArgs e)
    {
        if (Name.Text.Trim() == "" || !Email.Text.Contains("@") || Password.Text.Length < 8)
        { Message.Text = "Enter your name, a valid email, and a password of at least 8 characters."; return; }
        try
        {
            Db.Execute("INSERT INTO [USER](full_name,email,password_hash) VALUES(@p0,@p1,@p2)",
                       Name.Text.Trim(), Email.Text.Trim().ToLower(), Passwords.Hash(Password.Text));
            Message.Text = "Account created. You can log in now.";
        }
        catch (SqlException ex) { if (ex.Number != 2627 && ex.Number != 2601) throw; Message.Text = "This email is already registered."; }
    }
    void Login(object s, EventArgs e)
    {
        var t = Db.Query("SELECT user_id,password_hash FROM [USER] WHERE email=@p0 AND is_active=1", Email.Text.Trim().ToLower());
        if (t.Rows.Count == 0 || !Passwords.Verify(Password.Text, (string)t.Rows[0]["password_hash"]))
        { Message.Text = "Wrong email or password."; return; }
        Session["user"] = (int)t.Rows[0]["user_id"];
        Response.Redirect("Default.aspx");
    }
</script>
<!DOCTYPE html>
<html><body><form runat="server">
  <p><a href="Default.aspx">Home</a></p>
  <h2>Register / Login</h2>
  <p>Name (register only)<br/><asp:TextBox ID="Name" runat="server" MaxLength="100"/></p>
  <p>Email<br/><asp:TextBox ID="Email" runat="server" MaxLength="150"/></p>
  <p>Password<br/><asp:TextBox ID="Password" runat="server" TextMode="Password"/></p>
  <asp:Button runat="server" Text="Register" OnClick="Register"/>
  <asp:Button runat="server" Text="Login" OnClick="Login"/>
  <p><asp:Label ID="Message" runat="server"/></p>
</form></body></html>
