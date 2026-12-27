using System;
using System.Linq;

// Preliminary word-list classifier (FR-07). To be replaced by a trained model.
public static class Sentiment
{
    static readonly string[] Good = { "good", "great", "delicious", "tasty", "easy", "love", "loved", "excellent", "perfect", "amazing", "زاكي", "لذيذ", "رائع", "سهل", "ممتاز" };
    static readonly string[] Bad = { "bad", "awful", "bland", "hard", "terrible", "hate", "salty", "burnt", "worst", "disappointing", "سيء", "مالح", "صعب", "محروق" };
    static readonly string[] Negations = { "not", "never", "no", "مش", "غير" };

    public static string Analyze(string text)
    {
        var words = text.ToLowerInvariant().Split(new[] { ' ', '.', ',', '!', '?', '\n', '\r' }, StringSplitOptions.RemoveEmptyEntries);
        int score = 0;
        for (int i = 0; i < words.Length; i++)
        {
            int s = Good.Contains(words[i]) ? 1 : Bad.Contains(words[i]) ? -1 : 0;
            if (i > 0 && Negations.Contains(words[i - 1])) s = -s;
            score += s;
        }
        return score > 0 ? "Positive" : score < 0 ? "Negative" : "Neutral";
    }
}
