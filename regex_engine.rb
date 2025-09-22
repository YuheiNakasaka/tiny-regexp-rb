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
end
