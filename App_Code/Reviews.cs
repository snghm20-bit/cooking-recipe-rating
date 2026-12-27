// Review submission, simple duplicate detection, and rating (FR-06, FR-08, FR-09).
public static class Reviews
{
    public static void Save(int userId, int recipeId, string text)
    {
        // Flag text that the same user has already posted on another recipe.
        bool duplicate = Db.Query("SELECT 1 FROM REVIEW WHERE user_id=@p0 AND recipe_id<>@p1 AND comment_text=@p2",
                                  userId, recipeId, text).Rows.Count > 0;
        string sentiment = Sentiment.Analyze(text), flag = duplicate ? "Flagged" : "Normal";

        int updated = Db.Execute("UPDATE REVIEW SET comment_text=@p2, sentiment=@p3, flag_status=@p4, updated_at=GETDATE() WHERE user_id=@p0 AND recipe_id=@p1",
                                 userId, recipeId, text, sentiment, flag);
        if (updated == 0)
            Db.Execute("INSERT INTO REVIEW(user_id,recipe_id,comment_text,sentiment,flag_status) VALUES(@p0,@p1,@p2,@p3,@p4)",
                       userId, recipeId, text, sentiment, flag);

        // Positive = 5, Neutral = 3, Negative = 1; flagged reviews are excluded.
        Db.Execute(@"UPDATE RECIPE SET avg_rating=(SELECT AVG(CASE sentiment WHEN 'Positive' THEN 5.0 WHEN 'Neutral' THEN 3.0 ELSE 1.0 END)
                     FROM REVIEW WHERE recipe_id=@p0 AND flag_status='Normal') WHERE recipe_id=@p0", recipeId);
    }
}
