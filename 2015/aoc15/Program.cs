Console.WriteLine("Hello, World!");

void BestCombination(ReadOnlySpan<Ingredient> ingredients) {
    
}

record Ingredient(int[] Props)
{
    public Ingredient Parse(string s) => new(
        s.Split(',', StringSplitOptions.TrimEntries)
            .Select(s => int.Parse(s.Split(' ')[^1]))
            .SkipLast(1)
            .ToArray()
    );
}
