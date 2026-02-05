# frozen_string_literal: true

class TwentyOneTurnTimeoutJob < ApplicationJob
    queue_as :default

    def perform(table_id:, expected_position:, expected_turn_ends_at_iso:)
        table = Table.find(table_id)
        game = table.table_game
        return if game.nil? || !game.in_progress?

        # If turn moved on or changed, do nothing
        return unless game.current_position == expected_position
        return unless game.turn_ends_at&.iso8601 == expected_turn_ends_at_iso

        state = game.state

        # Auto-stand on timeout
        TwentyOne::Engine.apply_action!(state, pos: expected_position, action: "stand")

        # Advance turn or finish
        advance_after_action!(table, game, state)
        
        TwentyOne::Broadcaster.broadcast_table!(table.reload)
    end

    private

    def advance_after_action!(table, game, state)
        if TwentyOne::Engine.all_players_done?(state)
            TwentyOne::Engine.play_dealer!(state)
            game.update!(state: state, phase: "finished", current_position: nil, turn_ends_at: nil)
        else
            next_pos = next_active_position(table, game, state)
            turn_ends_at = 10.seconds.from_now

        game.update!(state: state, current_position: next_pos, turn_ends_at: turn_ends_at)

        self.class.set(wait_until: turn_ends_at).perform_later(
            table_id: table.id,
            expected_position: next_pos,
            expected_turn_ends_at_iso: turn_ends_at.iso8601
        )
        end
    end

    def next_active_position(table, game, state)
        taken = table.seats.where.not(user_id: nil).order(:position).pluck(:position)
        start = game.current_position

        idx = taken.index(start) || -1
        loop do
            idx = (idx + 1) % taken.length
            pos = taken[idx]
            return pos unless TwentyOne::Engine.player_done?(state, pos)
        end
    end
end
