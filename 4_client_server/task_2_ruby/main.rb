require 'socket'

class Casino
  STARTING_BALANCE = 100

  def initialize(random = Random.new)
    @random = random
    restart
  end

  def command(line)
    case line.split
    in ['balance']
      status
    in ['restart']
      return "Restart is available after game over. #{status}" unless @balance.zero?

      restart
      status
    in ['bet', ('even' | 'odd') => parity, amount]
      return "Game over. Enter restart. #{status}" if @balance.zero?

      stake = Integer(amount, 10, exception: false) if amount.match?(/\A[0-9]+\z/)
      return "Stake must be between 1 and #{@balance}." unless stake&.between?(1, @balance)

      dice = [@random.rand(1..6), @random.rand(1..6)]
      won = dice.sum.even? == (parity == 'even')
      @balance += won ? stake : -stake
      @played += 1
      @wins += 1 if won
      result = "Dice: #{dice.join(' + ')}. #{won ? 'Win.' : 'Loss.'} #{status}"
      result += ' Game over. Enter restart.' if @balance.zero?
      result
    else
      'Commands: bet even AMOUNT, bet odd AMOUNT, balance, restart, quit'
    end
  end

  def status
    "Balance: #{@balance}. Played: #{@played}. Won: #{@wins}. Lost: #{@played - @wins}."
  end

  private

  def restart
    @balance = STARTING_BALANCE
    @played = @wins = 0
  end
end

def serve(client)
  game = Casino.new
  client.puts(game.status)
  while (line = client.gets(1024))
    break unless line.end_with?("\n")
    break if line.strip == 'quit'

    client.puts(game.command(line))
  end
rescue IOError, SystemCallError
  # A disconnected client ends only its own session.
ensure
  client.close
end

def run(args)
  case args
  in ['server', port]
    TCPServer.open('0.0.0.0', Integer(port, 10)) do |listener|
      puts "Listening on port #{port}"
      $stdout.flush
      loop { Thread.new(listener.accept) { |client| serve(client) } }
    end
  in ['client', host, port]
    TCPSocket.open(host, Integer(port, 10)) do |socket|
      puts socket.gets
      puts 'Commands: bet even AMOUNT, bet odd AMOUNT, balance, restart, quit'
      $stdin.each_line do |line|
        socket.puts(line)
        break if line.strip == 'quit'

        reply = socket.gets
        break unless reply

        puts reply
      end
    end
  else
    abort 'Usage: ruby main.rb server PORT | client HOST PORT'
  end
end

if $PROGRAM_NAME == __FILE__
  begin
    run(ARGV)
  rescue ArgumentError, IOError, SystemCallError => error
    abort "Error: #{error.message}"
  end
end
