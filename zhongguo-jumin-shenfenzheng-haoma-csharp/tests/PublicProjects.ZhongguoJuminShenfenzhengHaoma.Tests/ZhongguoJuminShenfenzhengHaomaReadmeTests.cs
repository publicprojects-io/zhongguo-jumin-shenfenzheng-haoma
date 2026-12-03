// The README's code examples, run as tests so that the README cannot drift from the code.
// Generated from the same snippets as the README.
using System.Linq;
using Xunit;

namespace PublicProjects.Tests;

public class ZhongguoJuminShenfenzhengHaomaReadmeTests
{
    /// <summary>README: 1. Validate what the user typed</summary>
    [Fact]
    public void Tutorial1()
    {
        var typed = "11010519491231002X";
        if (ZhongguoJuminShenfenzhengHaoma.Validate(typed) is null)
        {
            // Accept the value.
        }
        Assert.True(ZhongguoJuminShenfenzhengHaoma.IsValid(typed));
    }

    /// <summary>README: 2. Tell the user what is wrong</summary>
    [Fact]
    public void Tutorial2()
    {
        static string Message(ZhongguoJuminShenfenzhengHaomaError error) => error switch
        {
                ZhongguoJuminShenfenzhengHaomaError.Characters => "This number contains characters that are not allowed.",
                ZhongguoJuminShenfenzhengHaomaError.Length => "This number has the wrong number of characters.",
                ZhongguoJuminShenfenzhengHaomaError.Checksum => "This number looks mistyped: its check digit does not match.",
                ZhongguoJuminShenfenzhengHaomaError.Date => "The date of birth in this number is not a real date.",
                ZhongguoJuminShenfenzhengHaomaError.Structure => "This number does not follow the issuing rules.",
            _ => "This number is not valid.",
        };

        var error = ZhongguoJuminShenfenzhengHaoma.Validate("\u00a71010519491231002X");
        Assert.Equal("This number contains characters that are not allowed.", error is { } e ? Message(e) : "");
    }

    /// <summary>README: 3. Keep the validated value</summary>
    [Fact]
    public void Tutorial3()
    {
        static string Record(ZhongguoJuminShenfenzhengHaoma id) => $"stored {id.Value.Length} characters";

        var id = ZhongguoJuminShenfenzhengHaoma.Parse("11010519491231002X");
        Assert.Equal("11010519491231002X", id.Value);
        Assert.Equal("stored 18 characters", Record(id));
    }

    /// <summary>README: 4. Normalize before storing</summary>
    [Fact]
    public void Tutorial4()
    {
        Assert.Equal("11010519491231002X", ZhongguoJuminShenfenzhengHaoma.Compact("11010519491231002X"));
    }

    /// <summary>README: 5. Check many values at once</summary>
    [Fact]
    public void Tutorial5()
    {
        string[] inputs = ["11010519491231002X", "\u00a71010519491231002X", ""];
        var accepted = inputs.Where(ZhongguoJuminShenfenzhengHaoma.IsValid).ToArray();
        Assert.Equal(new[] { "11010519491231002X" }, accepted);

        var problems = inputs.Select(ZhongguoJuminShenfenzhengHaoma.Validate).Where(error => error is not null).ToArray();
        Assert.Equal(2, problems.Length);
    }

    /// <summary>README: 6. Catch an invalid value</summary>
    [Fact]
    public void Tutorial6()
    {
        var thrown = Assert.Throws<ZhongguoJuminShenfenzhengHaomaException>(() => ZhongguoJuminShenfenzhengHaoma.Parse("\u00a71010519491231002X"));
        Assert.Equal(ZhongguoJuminShenfenzhengHaomaError.Characters, thrown.Error);
        Assert.False(ZhongguoJuminShenfenzhengHaoma.TryParse("\u00a71010519491231002X", out _));
    }
}
