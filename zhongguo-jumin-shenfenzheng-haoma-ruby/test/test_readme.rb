# frozen_string_literal: true

# The README's code examples, run as tests so that the README cannot drift from the code. Each
# line "expression # => value" in the README is an assertion here. Generated from the same
# snippets as the README.

require "minitest/autorun"
require "publicprojects/zhongguo_jumin_shenfenzheng_haoma"

class TestZhongguoJuminShenfenzhengHaomaReadme < Minitest::Test
  # README: Quick start.
  def test_quick_start
    # A well-formed value passes.
    assert_nil(PublicProjects::ZhongguoJuminShenfenzhengHaoma.validate("11010519491231002X"))
    assert_equal(true, PublicProjects::ZhongguoJuminShenfenzhengHaoma.valid?("11010519491231002X"))

    # A malformed value fails with the rule it broke.
    assert_equal(:characters, PublicProjects::ZhongguoJuminShenfenzhengHaoma.validate("\u{a7}1010519491231002X"))
  end

  # README: 1. Validate what the user typed.
  def test_tutorial_1
    typed = "11010519491231002X"
    assert_nil(PublicProjects::ZhongguoJuminShenfenzhengHaoma.validate(typed))
    assert_equal(true, PublicProjects::ZhongguoJuminShenfenzhengHaoma.valid?(typed))
  end

  # README: 2. Tell the user what is wrong.
  def test_tutorial_2
    messages = {
      characters: "This number contains characters that are not allowed.",
      length: "This number has the wrong number of characters.",
      checksum: "This number looks mistyped: its check digit does not match.",
      date: "The date of birth in this number is not a real date.",
      structure: "This number does not follow the issuing rules."
    }

    error = PublicProjects::ZhongguoJuminShenfenzhengHaoma.validate("\u{a7}1010519491231002X")
    assert_equal(:characters, error)
    assert_equal("This number contains characters that are not allowed.", messages.fetch(error))
  end

  # README: 3. Keep the validated value.
  def test_tutorial_3
    number = PublicProjects::ZhongguoJuminShenfenzhengHaoma::Identifier.parse("11010519491231002X")
    assert_equal("11010519491231002X", number.value)
    assert_equal("11010519491231002X", number.to_s)
    assert_equal("stored 18 characters", "stored #{number.value.length} characters")
  end

  # README: 4. Normalize before storing.
  def test_tutorial_4
    assert_equal("11010519491231002X", PublicProjects::ZhongguoJuminShenfenzhengHaoma.compact("11010519491231002X"))
  end

  # README: 5. Check many values at once.
  def test_tutorial_5
    inputs = ["11010519491231002X", "\u{a7}1010519491231002X", ""]
    assert_equal(["11010519491231002X"], inputs.select { |value| PublicProjects::ZhongguoJuminShenfenzhengHaoma.valid?(value) })
    assert_equal(2, inputs.count { |value| PublicProjects::ZhongguoJuminShenfenzhengHaoma.validate(value) })
  end

  # README: 6. Catch an invalid value.
  def test_tutorial_6
    error =
      begin
        PublicProjects::ZhongguoJuminShenfenzhengHaoma::Identifier.parse("\u{a7}1010519491231002X")
      rescue PublicProjects::ZhongguoJuminShenfenzhengHaoma::Error => e
        e
      end
    assert_equal(:characters, error.kind)
    assert_equal("characters that cannot appear in this identifier", error.message)
    assert_equal("characters that cannot appear in this identifier", PublicProjects::ZhongguoJuminShenfenzhengHaoma.describe(:characters))

    assert_nil(PublicProjects::ZhongguoJuminShenfenzhengHaoma::Identifier.try_parse("\u{a7}1010519491231002X"))
  end
end
