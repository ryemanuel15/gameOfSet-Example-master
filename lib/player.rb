class Player
    attr_accessor :name, :score
#sets up attributes for player class
    def initialize(name, score= 0)
        @name = name
        @score = score
    end

    def to_s
        "#{@name}"
    end

end