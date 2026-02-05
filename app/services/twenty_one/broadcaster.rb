# frozen_string_literal: true

module TwentyOne
  class Broadcaster
    def self.broadcast_table!(table)
      ActionCable.server.broadcast(
        "table:#{table.code}",
        {
          type: "table_update",
          payload: serialize(table)
        }
      )
    end

    def self.serialize(table)
      game = table.table_game

      base = {
        table: {
          code: table.code,
          seat_limit: table.seat_limit,
          status: table.status,
          seats: table.seats.order(:position).map do |seat|
            { position: seat.position, user: seat.user&.name }
          end
        }
      }

      return base.merge(game: nil) if game.nil?

      base.merge(
        game: {
          phase: game.phase,
          current_position: game.current_position,
          turn_ends_at: game.turn_ends_at&.iso8601,
          dealer: {
            cards: game.state["dealer"],
            total: TwentyOne::Engine.hand_total(game.state["dealer"])
          },
          players: game.state["players"].map do |pos, cards|
            {
              position: pos.to_i,
              user: table.seats.find_by(position: pos.to_i)&.user&.name,
              cards: cards,
              total: TwentyOne::Engine.hand_total(cards),
              done: game.state.dig("finished_players", pos) == true
            }
          end.sort_by { |p| p[:position] }
        }
      )
    end
  end
end
