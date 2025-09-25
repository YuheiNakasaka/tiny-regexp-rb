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

      start.add_transition(nil, @nfa.start)
      @nfa.accept.add_transition(nil, accept)
      @nfa.accept.add_transition(nil, start)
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
      ')' => :right_paren,
    }

    def initialize(pattern)
      @pattern = pattern
      @pos = 0
    end

    def tokenize
      tokens = []
      while @pos < @pattern.length
        char = @pattern[@pos]

        if SPECIAL_CHARS.key?(char)
          tokens << Token.new(SPECIAL_CHARS[char], nil)
        else
          tokens << Token.new(:char, char)
        end

        @pos += 1
      end

      tokens << Token.new(:eof, nil)
      tokens
    end
  end

  # TODO: トークン列 -> NFA
  class Parser
  end

  # TODO: NFA -> 受理するかどうか(≒文字列が正規表現にマッチするかどうか)
  class Evaluator
  end
end
