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
      @start = State.new
      @accept = State.new
      @accept.is_final = true
      @start.add_transition(@char, @accept)
      super(@start, @accept)
    end

    def to_s
      "#{@char}"
    end
  end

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

  def run
    # a
    puts Char.new('a')

    # ab
    puts Concat.new(Char.new('a'), Char.new('b'))
  end
end

RegexEngine.new.run
