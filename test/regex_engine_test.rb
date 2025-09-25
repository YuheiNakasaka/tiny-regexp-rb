require 'minitest/autorun'
require_relative '../regex_engine'

class TestRegexEngine < Minitest::Test
  def test_char
    assert_equal "a", RegexEngine::Char.new('a').to_s
  end

  def test_concat
    assert_equal "ab", RegexEngine::Concat.new(RegexEngine::Char.new('a'), RegexEngine::Char.new('b')).to_s
  end

  def test_concat_multiple_chars
    assert_equal "abc", RegexEngine::Concat.new(
      RegexEngine::Char.new('a'),
      RegexEngine::Concat.new(RegexEngine::Char.new('b'), RegexEngine::Char.new('c'))
    ).to_s
  end

  def test_or
    assert_equal "(a|b)", RegexEngine::Or.new(RegexEngine::Char.new('a'), RegexEngine::Char.new('b')).to_s
  end

  def test_or_concat_chars
    assert_equal "(a|bc)", RegexEngine::Or.new(
      RegexEngine::Char.new('a'),
      RegexEngine::Concat.new(RegexEngine::Char.new('b'), RegexEngine::Char.new('c'))
    ).to_s
  end

  def test_multiple_or_chars
    assert_equal "((a|b)|c)", RegexEngine::Or.new(
      RegexEngine::Or.new(
        RegexEngine::Char.new('a'),
        RegexEngine::Char.new('b')
      ),
      RegexEngine::Char.new('c')
    ).to_s
  end

  def test_repeat
    assert_equal "a*", RegexEngine::Repeat.new(RegexEngine::Char.new('a')).to_s
  end

  def test_repeat_concat_chars
    assert_equal "ab*", RegexEngine::Repeat.new(RegexEngine::Concat.new(RegexEngine::Char.new('a'), RegexEngine::Char.new('b'))).to_s
  end

  def test_repeat_or_chars
    assert_equal "(a|b)*", RegexEngine::Repeat.new(RegexEngine::Or.new(RegexEngine::Char.new('a'), RegexEngine::Char.new('b'))).to_s
  end

  def test_token
    assert_equal "type: a", RegexEngine::Token.new('type', 'a').to_s
  end

  def test_token_multiple_chars
    assert_equal "type: value", RegexEngine::Token.new('type', 'value').to_s
  end

end
