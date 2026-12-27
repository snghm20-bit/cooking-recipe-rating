<%@ Page Language="C#" %>
<script runat="server">
    protected System.Data.DataRow Item;
    protected System.Data.DataTable List;
    int id;
    void Page_Load(object s, EventArgs e)
    {
        if (!int.TryParse(Request.QueryString["id"], out id)) { Response.Redirect("Default.aspx"); return; }
        Load_();
    }
    void Load_()
    {
        var t = Db.Query("SELECT * FROM RECIPE WHERE recipe_id=@p0", id);
        if (t.Rows.Count == 0) { Response.Redirect("Default.aspx"); return; }
        Item = t.Rows[0];
        List = Db.Query("SELECT u.full_name,r.comment_text,r.sentiment FROM REVIEW r JOIN [USER] u ON u.user_id=r.user_id WHERE r.recipe_id=@p0 AND r.flag_status='Normal'", id);
    }
    void Send(object s, EventArgs e)
    {
        if (Session["user"] == null) { Response.Redirect("Account.aspx"); return; }
        var text = Comment.Text.Trim();
        if (text.Length < 10 || text.Length > 1000) { Message.Text = "The review must be 10 to 1000 characters."; return; }
        Reviews.Save((int)Session["user"], id, text);
        Response.Redirect("Recipe.aspx?id=" + id);
    }
</script>
<!DOCTYPE html>
<html><body><form runat="server">
  <p><a href="Default.aspx">Home</a></p>
  <h2><%: Item["title"] %></h2>
  <p>Rating: <%: Item["avg_rating"] == DBNull.Value ? "Not Yet Rated" : string.Format("{0:0.0}", Item["avg_rating"]) %></p>
  <h3>Ingredients</h3><p style="white-space:pre-line"><%: Item["ingredients"] %></p>
  <h3>Instructions</h3><p style="white-space:pre-line"><%: Item["instructions"] %></p>
  <h3>Reviews</h3>
  <ul><% foreach (System.Data.DataRow r in List.Rows) { %>
    <li><b><%: r["full_name"] %></b>: <%: r["comment_text"] %> [<%: r["sentiment"] %>]</li>
  <% } %></ul>
  <asp:TextBox ID="Comment" runat="server" TextMode="MultiLine" Rows="4" MaxLength="1000"/><br/>
  <asp:Button runat="server" Text="Submit review" OnClick="Send"/>
  <p><asp:Label ID="Message" runat="server"/></p>
</form></body></html>
