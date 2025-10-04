class Card
  #sets up the card class with each different card variable 
  SIZE = %w[1 2 3].freeze

  SHAPE = %w[diamond squiggle bar].freeze

  COLOR = %w[red green blue].freeze

  SHADE = %w[full clear dashed].freeze
  
  attr_reader :size, :shape, :color, :shade
  #initialize 
  def initialize(size:, shape:, color:, shade:)
    @size = size
    @shape = shape
    @color = color
    @shade = shade
  end
    
  #sets up draw command
  def self.draw 
    new(size: SIZE.sample, shape: SHAPE.sample, color: COLOR.sample, shade: SHADE.sample)
  end
  
  def to_s
    "#{size} #{shape} #{color} #{shade}"
  end
  
  end

