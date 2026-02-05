module Api
    class GamesController < BaseController
        before_action :authenticate_user!

        def start
            table = Table.find_by!(code: params[:code].to_s.upcase)

            # Must be seated to start (simple rule for now)
            my_seat = table.seats.find_by(user_id: current_user.id)
            unless my_seat
                    render json: { error: "Claim a seat before starting" }, status: :forbidden
                    return
            end

            taken_positions = table.seats.where.not(user_id: nil).order(:position).pluck(:position)
            if taken_positions.empty?
                render json: { error: "Need at least one player" }, status: :unprocessable_entity
                return
            end

            game = table.table_game || table.build_table_game
            if game.in_progress?
                render json: { error: "Game already started" }, status: :conflict
                return
            end

            state = TwentyOne::Engine.build_new_state(seat_positions: taken_positions, decks: 6)
            TwentyOne::Engine.deal_initial!(state, seat_positions: taken_positions)

            first_position = taken_positions.first
            turn_ends_at = 10.seconds.from_now

            game.update!(
                phase: "in_progress",
                state: state,
                current_position: first_position,
                turn_ends_at: turn_ends_at,
                started_at: Time.current
            )

            TwentyOneTurnTimeoutJob.set(wait_until: turn_ends_at).perform_later(
                table_id: table.id,
                expected_position: first_position,
                expected_turn_ends_at_iso: turn_ends_at.iso8601
            )

            TwentyOne::Broadcaster.broadcast_table!(table)

            render json: TwentyOne::Broadcaster.serialize(table), status: :ok
        end

        def action
            table = Table.find_by!(code: params[:code].to_s.upcase)
            game = table.table_game

            if game.nil? || !game.in_progress?
                render json: { error: "Game is not in progress" }, status: :conflict
                return
            end

            seat = table.seats.find_by(user_id: current_user.id)
            unless seat
                render json: { error: "You are not seated at this table" }, status: :forbidden
                return
            end

            if seat.position != game.current_position
                render json: { error: "Not your turn", current_position: game.current_position }, status: :forbidden
                return
            end

            action = params.require(:action).to_s
            unless TwentyOne::Engine::ACTIONS.include?(action)
                render json: { error: "Invalid action" }, status: :unprocessable_entity
                return
            end

            # If time already expired, deny (timeout job will auto-stand)
            if game.turn_ends_at && Time.current > game.turn_ends_at
                render json: { error: "Turn expired" }, status: :conflict
                return
            end

            state = game.state
            TwentyOne::Engine.apply_action!(state, pos: seat.position, action: action)

            if TwentyOne::Engine.all_players_done?(state)
                TwentyOne::Engine.play_dealer!(state)
                game.update!(state: state, phase: "finished", current_position: nil, turn_ends_at: nil)
            else
                next_pos = next_active_position(table, game, state)
                turn_ends_at = 10.seconds.from_now

                game.update!(state: state, current_position: next_pos, turn_ends_at: turn_ends_at)

                TwentyOneTurnTimeoutJob.set(wait_until: turn_ends_at).perform_later(
                table_id: table.id,
                expected_position: next_pos,
                expected_turn_ends_at_iso: turn_ends_at.iso8601
                )
            end

            TwentyOne::Broadcaster.broadcast_table!(table)

            render json: TwentyOne::Broadcaster.serialize(table), status: :ok

        end

        private

        def serialize_game(table, game)
        {
            table: {
            code: table.code,
            seat_limit: table.seat_limit,
            status: table.status
            },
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
        }
        end

        def next_active_position(table, game, state)
            taken = table.seats.where.not(user_id: nil).order(:position).pluck(:position)
            idx = taken.index(game.current_position) || -1

            loop do
                idx = (idx + 1) % taken.length
                pos = taken[idx]
                return pos unless TwentyOne::Engine.player_done?(state, pos)
            end
        end
    end
end
