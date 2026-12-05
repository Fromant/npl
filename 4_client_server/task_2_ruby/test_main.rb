require_relative 'main'

class FixedDice
  def initialize(*rolls)
    @rolls = rolls
  end

  def rand(_range)
    @rolls.shift
  end
end

def check(condition)
  raise "Check failed at #{caller.first}" unless condition
end

game = Casino.new(FixedDice.new(1, 1, 1, 2))
check(game.command('balance').include?('Balance: 100. Played: 0.'))
%w[0 -1 101 1.5].each { |stake| check(game.command("bet even #{stake}").start_with?('Stake must')) }
check(game.command('bet even 20').include?('Win. Balance: 120. Played: 1. Won: 1. Lost: 0.'))
check(game.command('restart').start_with?('Restart is available after game over.'))
check(game.command('bet even 120').include?('Loss. Balance: 0. Played: 2. Won: 1. Lost: 1. Game over.'))
check(game.command('bet odd 1').start_with?('Game over.'))
check(game.command('restart') == 'Balance: 100. Played: 0. Won: 0. Lost: 0.')

other = Casino.new(FixedDice.new(1, 2))
check(other.command('bet odd 5').include?('Win. Balance: 105.'))
check(game.command('balance').start_with?('Balance: 100.'))
puts 'All tests passed'
