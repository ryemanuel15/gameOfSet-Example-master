require_relative 'player_creator'
require_relative 'card'
#handles main gameplay
class Game
  #game conditions 
  WIN_CON = 4
  BOARD_SIZE = 12
 #set up variables for unicode shapes for easy printing later
 WHITE_SQUARE = "\u25A1"
  BLACK_SQUARE = "\u25A0"
  HALF_SQUARE = "\u25E8"

  WHITE_CIRCLE = "\u25CB"  
  BLACK_CIRCLE = "\u25CF"  
  HALF_CIRCLE = "\u25D1"  

  WHITE_TRIANGLE = "\u25B3"  
  BLACK_TRIANGLE = "\u25B2"  
  HALF_TRIANGLE = "\u25EE"
    #initialize global variables
    def initialize
        @player_creator = PlayerCreator.new
        @players = []     
        @deck = []
        @board = []
        @board_size = BOARD_SIZE
        
    end

    def add_players
        @players = @player_creator.get_players
        puts "Welcome #{@players.join(' and ')}"

    end

    #method to check if a set is valid
    def set?(a, b, c)
        %i[size shape color shade].all? do |cnd|
          cmp = [a, b, c].map { |card| card.public_send(cnd) }
          set = cmp.uniq.size
          set == 1 || set == 3
        end
    end

    #method to actually print card with correct color, symbol and amount
    def color_print(text, color)
    code = case color
           when "red"   then 31
           when "green" then 32
           when "blue"  then 34
           end
    "\e[#{code}m#{text}\e[0m"
  end

  # Map a card to a unicode shape
  def set_symbol(shape, shade)
    case shape
    when "diamond"
        case shade
        when "full"  then BLACK_SQUARE
        when "clear" then WHITE_SQUARE
        else              HALF_SQUARE
        end
    when "squiggle"
        case shade
        when "full"  then BLACK_CIRCLE
        when "clear" then WHITE_CIRCLE
        else              HALF_CIRCLE
        end
    when "bar"
      case shade
      when "full"  then BLACK_TRIANGLE
      when "clear" then WHITE_TRIANGLE
      else              HALF_TRIANGLE
      end
    end
  end
    
    #method to help set up card for print
    def draw_card(card)
      symbol = set_symbol(card.shape, card.shade)
      amount = symbol * card.size.to_i
      puts color_print(amount, card.color)
    end
      
    # method to refill board to @board_size value
    def refill_board(index)
      index.sort.reverse.each {|i| @board.delete_at(i)}
      while @board.size < @board_size
        @board << @deck.shift
      end
    end
    
    #method that builds a complete set! deck with each possible combination of the 4 variables, shuffles at end
    def build_deck
    sizes  = Card::SIZE
    shapes = Card::SHAPE
    colors = Card::COLOR
    shades = Card::SHADE

    @deck = sizes.product(shapes, colors, shades).map do |sz, sh, co, sd|
      Card.new(size: sz, shape: sh, color: co, shade: sd)
    end.shuffle
  end

  #method to display entire board on terminal
   def print_board
    puts "\nBoard:"
    @board.each_with_index do |card, i|
      print "#{i + 1}: "
      draw_card(card)

    end
    puts
  end

    #method to see if a set is possible on board
    def set_possible?
      (0...@board.size).to_a.combination(3).any? { |x, y, z| set?(@board[x], @board[y], @board[z]) }
    end 

    def start
      build_deck 
      #set up deck of 81 unique cards

      @players.each {|p| p.score = 0}

      #deal board
      @board_size.times do 
        @board << @deck.shift
      end

      
      
      
      puts "Please type the numbers of the 3 cards in a set sparated by spaces (i.e. 1 5 11) type exit to exit "

      loop do #game loop
        #PLAYER 1s TURN
        loop do # p1 loop
          if @players.map(&:score).max.to_i > WIN_CON #checks if player 2 won 
            break
          end

          print_board #display board

          printf"%s's score: %d\n",@players[0],@players[0].score
          printf"%s's score: %d\n",@players[1],@players[1].score
          printf "%s's Turn...\n", @players[0]
          puts "If no set exists, enter none"
          #print tips and score
        
          set1 = gets&.strip #gets input

          case set1 #handle commands
          when "exit"
            exit
          when "none"
            if set_possible?
              puts "A set is still on the board..."
              break #skip turn if wrong
            else
              @board_size += 3
              refill_board
              next #redo  turn if right
            end
          else  #handling potential set

            nums1 = set1.split
            ints1 = nums1.map {|n| Integer(n, exception: false)}.compact
            #array value manipulation and checking if values are valid
            if ints1.size != 3
              puts "Input must be 3 integers"
              next
            end
            
            index1 = ints1.map {|i| i - 1}

            if index1.any? {|i| i < 0 || i >= @board.size}
              puts "Inputs must be in range"
              next 
            end

            index1.sort!

            if set?(@board[index1[0]],@board[index1[1]],@board[index1[2]])

              puts "Thats a SET!"
              @players[0].score += 1 #add 1 point if right

              refill_board(index1)
            else 

              puts "Not a SET..." #skip turn if wrong

            end
          end
          break
        end  




        loop do
          #PLAYER 2'S TURN 
          if @players.map(&:score).max.to_i > WIN_CON #checks if player 1 won
            break
          end

          print_board #display board

          printf"%s's score: %d\n",@players[0],@players[0].score
          printf"%s's score: %d\n",@players[1],@players[1].score
          printf "%s's Turn...\n", @players[1]
          puts "If no set exists, enter none"
          #hints and score
        
          set2 = gets&.strip #gets input

          case set2 
            #handles commands
          when "exit"
            exit 
          when  "none"
            if set_possible?
              puts "A set is still on the board..."
              break #skip turn if wrong
            else
              @board_size += 3
              refill_board
              next #redo player turn if right
            end
          else #handle potential set input

            nums2 = set2.split
            ints2 = nums2.map {|n| Integer(n, exception: false)}.compact
            #array value manipulation
            if ints2.size != 3
              puts "Input must be 3 integers"
              next
            end
            
            index2 = ints2.map {|i| i - 1}

            if index2.any? {|i| i < 0 || i >= @board.size}
              puts "Inputs must be in range"
              next 
            end

            index2.sort!

            if set?(@board[index2[0]],@board[index2[1]],@board[index2[2]])

              puts "Thats a SET!"
              @players[1].score += 1 #add 1 point if player is right
            
              refill_board(index2)
              else 

              puts "Not a SET..." #skip turn if wrong

              end
          break
        end
      end

       if @players.map(&:score).max.to_i > WIN_CON #main gameplay loop breaks 
            break
          end
    end

    winner = @players.find {|p| p.score > WIN_CON} #find and display winner
    printf"%s Wins!\n",winner

end
end
