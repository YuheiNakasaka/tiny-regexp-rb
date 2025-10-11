class RegexEngine
  # NFAを構成する状態
  class State
    attr_accessor :transitions, :is_final

    def initialize
      @transitions = Hash.new { |hash, key| hash[key] = [] }
      @is_final = false
    end

    def add_transition(char, state)
      @transitions[char] << state
    end

    def get_transitions(char)
      @transitions[char]
    end
  end

  # NFA = 開始状態(Q)と受理状態(F)を持てばOK
  class NFA
    attr_accessor :start, :accept

    def initialize(start_state, accept_state)
      @start = start_state
      @accept = accept_state
    end
  end

  # 文字のNFA
  class Char < NFA
    attr_accessor :char

    def initialize(char)
      @char = char
      start = State.new
      accept = State.new
      accept.is_final = true
      start.add_transition(@char, accept)
      super(start, accept)
    end

    def to_s
      "#{@char}"
    end
  end

  # 連結
  class Concat < NFA
    attr_accessor :left, :right

    def initialize(left, right)
      @left = left
      @right = right
      @left.accept.is_final = false
      @left.accept.add_transition(nil, @right.start)
      super(@left.start, @right.accept)
    end

    def to_s
      "#{@left}#{@right}"
    end
  end

  # 選択
  class Or < NFA
    attr_accessor :nfa1, :nfa2

    def initialize(nfa1, nfa2)
      @nfa1 = nfa1
      @nfa2 = nfa2
      start = State.new
      accept = State.new
      accept.is_final = true

      @nfa1.accept.is_final = false
      @nfa1.accept.add_transition(nil, accept)
      @nfa2.accept.is_final = false
      @nfa2.accept.add_transition(nil, accept)

      start.add_transition(nil, @nfa1.start)
      start.add_transition(nil, @nfa2.start)
      super(start, accept)
    end

    def to_s
      "(#{@nfa1}|#{@nfa2})"
    end
  end

  # クリーネ閉包(いわゆる繰り返し)
  class Repeat < NFA
    attr_accessor :nfa

    def initialize(nfa)
      @nfa = nfa
      start = State.new
      accept = State.new

      start.add_transition(nil, accept)
      start.add_transition(nil, @nfa.start)
      @nfa.accept.is_final = false
      @nfa.accept.add_transition(nil, @nfa.start)
      @nfa.accept.add_transition(nil, accept)
      accept.is_final = true
      super(start, accept)
    end

    def to_s
      "#{@nfa}*"
    end
  end

  # トークンの定義
  class Token
    attr_accessor :type, :value

    def initialize(type, value)
      @type = type
      @value = value
    end

    def to_s
      "#{@type}: #{@value}"
    end
  end

  # 正規表現 -> トークン列
  class Lexer
    SPECIAL_CHARS = {
      '|' => :or,
      '*' => :repeat,
      '(' => :left_paren,
      ')' => :right_paren
    }

    def initialize(pattern)
      @pattern = pattern
      @pos = 0
    end

    def tokenize
      tokens = [] # : Array[Token]
      while @pos < @pattern.length
        char = @pattern[@pos]

        tokens << if SPECIAL_CHARS.key?(char)
                    Token.new(SPECIAL_CHARS[char], nil)
                  else
                    Token.new(:char, char)
                  end

        @pos += 1
      end

      tokens << Token.new(:eof, nil)
      tokens
    end
  end

  class ASTNode
    attr_accessor :type, :value, :left, :right

    def initialize(type, value, left = nil, right = nil)
      @type = type
      @value = value
      @left = left
      @right = right
    end

    def to_s
      case @type
      when :char
        value.to_s
      when :concat
        "#{@left}#{@right}"
      when :or
        "(#{@left}|#{@right})"
      when :repeat
        "#{@left}*"
      else
        raise "Unexpected type: #{@type}"
      end
    end
  end

  # トークン列 -> AST
  # 再帰下降構文解析(https://www.sigbus.info/compilerbook#%E5%86%8D%E5%B8%B0%E4%B8%8B%E9%99%8D%E6%A7%8B%E6%96%87%E8%A7%A3%E6%9E%90)を使う
  class Parser
    def initialize(tokens)
      @tokens = tokens
      @pos = 0
    end

    def parse
      result = parse_or
      raise 'Failed to parse' if current_token.type != :eof

      result
    end

    private

    def current_token
      @tokens[@pos] || Token.new(:eof, nil)
    end

    def consume(expected_type = nil)
      token = current_token
      raise "#{token.type} != #{expected_type}" if expected_type && token.type != expected_type

      @pos += 1
      token
    end

    def parse_or
      left = parse_concat

      while current_token.type == :or
        consume(:or)
        right = parse_concat
        left = ASTNode.new(:or, nil, left, right)
      end

      left
    end

    def parse_concat
      nodes = [] # : Array[ASTNode?]

      nodes << parse_repeat while %i[char left_paren].include?(current_token.type)

      return nil if nodes.empty?

      nodes.reduce do |left, right|
        ASTNode.new(:concat, nil, left, right)
      end
    end

    def parse_repeat
      node = parse_atom

      while current_token.type == :repeat
        consume(:repeat)
        node = ASTNode.new(:repeat, nil, node, nil)
      end

      node
    end

    def parse_atom
      case current_token.type
      when :char
        char = consume(:char)
        ASTNode.new(:char, char.value, nil, nil)
      when :left_paren
        consume(:left_paren)
        node = parse_or
        consume(:right_paren)
        node
      else
        raise "Unexpected token: #{current_token.type}"
      end
    end
  end

  # AST -> NFA
  class ASTToNFA
    # ただの木なので再帰的にDFSするだけ
    def build(ast)
      return nil if ast.nil?

      case ast.type
      when :char
        build_char(ast)
      when :concat
        build_concat(ast.left, ast.right)
      when :or
        build_or(ast.left, ast.right)
      when :repeat
        build_repeat(ast.left)
      else
        raise "Unexpected type: #{ast.type}"
      end
    end

    private

    def build_char(ast)
      Char.new(ast.value)
    end

    def build_concat(left, right)
      left_nfa = build(left)
      right_nfa = build(right)
      Concat.new(left_nfa, right_nfa)
    end

    def build_or(left, right)
      left_nfa = build(left)
      right_nfa = build(right)
      Or.new(left_nfa, right_nfa)
    end

    def build_repeat(left)
      left_nfa = build(left)
      Repeat.new(left_nfa)
    end
  end

  # NFA -> 受理するかどうか(≒文字列が正規表現にマッチするかどうか)
  class Evaluator
    attr_accessor :nfa

    def initialize(nfa)
      @nfa = nfa
    end

    def match?(text)
      return false if @nfa.nil?

      current_states = epsilon_closure([@nfa.start])

      text.each_char do |char|
        next_states = Set.new
        current_states.each do |state|
          state.get_transitions(char).each do |next_state|
            next_states.add(next_state)
          end
        end

        current_states = epsilon_closure(next_states)

        return false if current_states.empty?
      end

      current_states.any?(&:is_final)
    end

    private

    # 到達可能な状態の集合 & 幅優先探索みたいな感じで実装する
    def epsilon_closure(states)
      closure = Set.new(states)
      stack = states.to_a

      until stack.empty?
        state = stack.pop

        state.get_transitions(nil).each do |next_state|
          unless closure.include?(next_state)
            closure.add(next_state)
            stack.push(next_state)
          end
        end
      end

      closure
    end
  end

  def initialize(pattern)
    @pattern = pattern
    compile
  end

  def match?(text)
    Evaluator.new(@nfa).match?(text)
  end

  private

  def compile
    tokens = Lexer.new(@pattern).tokenize
    ast = Parser.new(tokens).parse
    @nfa = ASTToNFA.new.build(ast)
  end
end
