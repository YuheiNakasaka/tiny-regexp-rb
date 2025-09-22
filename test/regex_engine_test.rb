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
end
