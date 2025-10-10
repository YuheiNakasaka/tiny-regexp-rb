require 'minitest/autorun'
require_relative '../regex_engine'

class TestRegexEngine < Minitest::Test
  def test_char
    assert_equal 'a', RegexEngine::Char.new('a').to_s
  end

  def test_concat
    assert_equal 'ab', RegexEngine::Concat.new(RegexEngine::Char.new('a'), RegexEngine::Char.new('b')).to_s
  end

  def test_concat_multiple_chars
    assert_equal 'abc', RegexEngine::Concat.new(
      RegexEngine::Char.new('a'),
      RegexEngine::Concat.new(RegexEngine::Char.new('b'), RegexEngine::Char.new('c'))
    ).to_s
  end

  def test_or
    assert_equal '(a|b)', RegexEngine::Or.new(RegexEngine::Char.new('a'), RegexEngine::Char.new('b')).to_s
  end

  def test_or_concat_chars
    assert_equal '(a|bc)', RegexEngine::Or.new(
      RegexEngine::Char.new('a'),
      RegexEngine::Concat.new(RegexEngine::Char.new('b'), RegexEngine::Char.new('c'))
    ).to_s
  end

  def test_multiple_or_chars
    assert_equal '((a|b)|c)', RegexEngine::Or.new(
      RegexEngine::Or.new(
        RegexEngine::Char.new('a'),
        RegexEngine::Char.new('b')
      ),
      RegexEngine::Char.new('c')
    ).to_s
  end

  def test_repeat
    assert_equal 'a*', RegexEngine::Repeat.new(RegexEngine::Char.new('a')).to_s
  end

  def test_repeat_concat_chars
    assert_equal 'ab*',
                 RegexEngine::Repeat.new(RegexEngine::Concat.new(RegexEngine::Char.new('a'),
                                                                 RegexEngine::Char.new('b'))).to_s
  end

  def test_repeat_or_chars
    assert_equal '(a|b)*',
                 RegexEngine::Repeat.new(RegexEngine::Or.new(RegexEngine::Char.new('a'),
                                                             RegexEngine::Char.new('b'))).to_s
  end

  def test_token
    assert_equal 'type: a', RegexEngine::Token.new('type', 'a').to_s
  end

  def test_token_multiple_chars
    assert_equal 'type: value', RegexEngine::Token.new('type', 'value').to_s
  end

  def test_lexer
    tokens = RegexEngine::Lexer.new('abc').tokenize
    assert_equal 'char: a', tokens[0].to_s
    assert_equal 'char: b', tokens[1].to_s
    assert_equal 'char: c', tokens[2].to_s
    assert_equal 'eof: ', tokens[3].to_s
  end

  def test_lexer_special_chars
    tokens = RegexEngine::Lexer.new('a|b(c*)').tokenize
    assert_equal 'char: a', tokens[0].to_s
    assert_equal 'or: ', tokens[1].to_s
    assert_equal 'char: b', tokens[2].to_s
    assert_equal 'left_paren: ', tokens[3].to_s
    assert_equal 'char: c', tokens[4].to_s
    assert_equal 'repeat: ', tokens[5].to_s
    assert_equal 'right_paren: ', tokens[6].to_s
    assert_equal 'eof: ', tokens[7].to_s
  end

  def test_parser_pat0
    tokens = RegexEngine::Lexer.new('ab').tokenize
    ast = RegexEngine::Parser.new(tokens).parse
    assert_equal 'ab', ast.to_s
  end

  def test_parser_pat1
    tokens = RegexEngine::Lexer.new('(a|b)').tokenize
    ast = RegexEngine::Parser.new(tokens).parse
    assert_equal '(a|b)', ast.to_s
  end

  def test_parser_pat2
    tokens = RegexEngine::Lexer.new('(a|bc)').tokenize
    ast = RegexEngine::Parser.new(tokens).parse
    assert_equal '(a|bc)', ast.to_s
  end

  def test_parser_pat3
    tokens = RegexEngine::Lexer.new('(a*|bc)').tokenize
    ast = RegexEngine::Parser.new(tokens).parse
    assert_equal '(a*|bc)', ast.to_s
  end

  def test_parser_pat4
    tokens = RegexEngine::Lexer.new('(a*|bc)*').tokenize
    ast = RegexEngine::Parser.new(tokens).parse
    assert_equal '(a*|bc)*', ast.to_s
  end

  def test_parser_pat5
    tokens = RegexEngine::Lexer.new('(a|ab)c').tokenize
    ast = RegexEngine::Parser.new(tokens).parse
    assert_equal '(a|ab)c', ast.to_s
  end

  def test_ast_to_nfa
    tokens = RegexEngine::Lexer.new('(a|ab)c').tokenize
    ast = RegexEngine::Parser.new(tokens).parse
    nfa = RegexEngine::ASTToNFA.new.build(ast)
    assert_equal '(a|ab)c', nfa.to_s
  end

  def test_evaluator_pat0
    tokens = RegexEngine::Lexer.new('(a|ab)c').tokenize
    ast = RegexEngine::Parser.new(tokens).parse
    nfa = RegexEngine::ASTToNFA.new.build(ast)
    evaluator = RegexEngine::Evaluator.new(nfa)
    assert_equal true, evaluator.match?('abc')
    assert_equal true, evaluator.match?('ac')
    assert_equal false, evaluator.match?('ab')
    assert_equal false, evaluator.match?('a')
    assert_equal false, evaluator.match?('c')
  end

  def test_evaluator_pat1
    tokens = RegexEngine::Lexer.new('(a|ab)*c').tokenize
    ast = RegexEngine::Parser.new(tokens).parse
    nfa = RegexEngine::ASTToNFA.new.build(ast)
    evaluator = RegexEngine::Evaluator.new(nfa)
    assert_equal true, evaluator.match?('abc')
    assert_equal true, evaluator.match?('ac')
    assert_equal true, evaluator.match?('c')
    assert_equal false, evaluator.match?('ab')
    assert_equal false, evaluator.match?('a')
  end

  def test_regex_engine_pat0
    assert_equal true, RegexEngine.new('(a|ab)c').match?('abc')
    assert_equal true, RegexEngine.new('(a|ab)c').match?('ac')
    assert_equal false, RegexEngine.new('(a|ab)c').match?('c')
    assert_equal false, RegexEngine.new('(a|ab)c').match?('ab')
    assert_equal false, RegexEngine.new('(a|ab)c').match?('a')
  end

  def test_regex_engine_pat1
    assert_equal true, RegexEngine.new('(a|ab)*c').match?('abc')
    assert_equal true, RegexEngine.new('(a|ab)*c').match?('ac')
    assert_equal true, RegexEngine.new('(a|ab)*c').match?('c')
    assert_equal false, RegexEngine.new('(a|ab)*c').match?('ab')
    assert_equal false, RegexEngine.new('(a|ab)*c').match?('a')
  end

  def test_regex_engine_pat2
    assert_equal true, RegexEngine.new('a|b|c').match?('a')
    assert_equal true, RegexEngine.new('a|b|c').match?('b')
    assert_equal true, RegexEngine.new('a|b|c').match?('c')
    assert_equal false, RegexEngine.new('a|b|c').match?('ab')
    assert_equal false, RegexEngine.new('a|b|c').match?('ac')
    assert_equal false, RegexEngine.new('a|b|c').match?('bc')
    assert_equal false, RegexEngine.new('a|b|c').match?('abc')
  end

  def test_regex_engine_pat3
    assert_equal true, RegexEngine.new('a(b|c)').match?('ab')
    assert_equal true, RegexEngine.new('a(b|c)').match?('ac')
    assert_equal false, RegexEngine.new('a(b|c)').match?('bc')
    assert_equal false, RegexEngine.new('a(b|c)').match?('abc')
    assert_equal false, RegexEngine.new('a(b|c)').match?('a')
    assert_equal false, RegexEngine.new('a(b|c)').match?('b')
    assert_equal false, RegexEngine.new('a(b|c)').match?('c')
  end
end
