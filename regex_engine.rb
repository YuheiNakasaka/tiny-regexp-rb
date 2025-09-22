class RegexEngine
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
end
