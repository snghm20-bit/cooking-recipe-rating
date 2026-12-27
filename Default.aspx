<%@ Page Language="C#" %>
<script runat="server">
    protected System.Data.DataTable Recipes;
    void Page_PreRender(object s, EventArgs e)
    {
        Recipes = Db.Query("SELECT recipe_id,title,difficulty,avg_rating FROM RECIPE WHERE title LIKE @p0 OR ingredients LIKE @p0 ORDER BY created_at DESC",
                           "%" + Search.Text.Trim() + "%");
    }
    void Add(object s, EventArgs e)
    {
        if (Session["user"] == null) { Response.Redirect("Account.aspx"); return; }
        if (RecipeTitle.Text.Trim() == "" || Ingredients.Text.Trim() == "" || Instructions.Text.Trim() == "")
        { Message.Text = "Title, ingredients, and instructions are required."; return; }
        Db.Execute("INSERT INTO RECIPE(user_id,title,ingredients,instructions,difficulty) VALUES(@p0,@p1,@p2,@p3,@p4)",
                   Session["user"], RecipeTitle.Text.Trim(), Ingredients.Text.Trim(), Instructions.Text.Trim(), Difficulty.SelectedValue);
        Response.Redirect("Default.aspx");
    }
</script>
<!DOCTYPE html>
<html><body><form runat="server">
  <p><a href="Account.aspx">Register / Login</a></p>
  <h2>Recipes</h2>
  <asp:TextBox ID="Search" runat="server"/> <asp:Button runat="server" Text="Search"/>
  <ul>
    <% foreach (System.Data.DataRow r in Recipes.Rows) { %>
      <li><a href="Recipe.aspx?id=<%= r["recipe_id"] %>"><%: r["title"] %></a>
          (<%: r["difficulty"] %>) - Rating: <%: r["avg_rating"] == DBNull.Value ? "Not Yet Rated" : string.Format("{0:0.0}", r["avg_rating"]) %></li>
    <% } %>
  </ul>
  <h3>Add a recipe</h3>
  <p>Title<br/><asp:TextBox ID="RecipeTitle" runat="server" MaxLength="150"/></p>
  <p>Ingredients<br/><asp:TextBox ID="Ingredients" runat="server" TextMode="MultiLine" Rows="4"/></p>
  <p>Instructions<br/><asp:TextBox ID="Instructions" runat="server" TextMode="MultiLine" Rows="4"/></p>
  <p>Difficulty <asp:DropDownList ID="Difficulty" runat="server">
    <asp:ListItem>Easy</asp:ListItem><asp:ListItem>Medium</asp:ListItem><asp:ListItem>Hard</asp:ListItem></asp:DropDownList></p>
  <asp:Button runat="server" Text="Add recipe" OnClick="Add"/>
  <p><asp:Label ID="Message" runat="server"/></p>
</form></body></html>
