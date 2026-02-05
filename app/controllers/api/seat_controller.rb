module Api
    class SeatsController < BaseController
        include TableSerialization

        before_action :authenticate_user!

        # POST /api/tables/:code/seats/:position/claim
        def claim
            table = Table.find_by!(code: params[:code].to_s.upcase)

            # Require the user to have joined the table first (membership = "in the lobby")
            unless TableMembership.exists?(table: table, user: current_user)
                render json: { error: "Join the table before claiming a seat" }, status: :forbidden
                return
            end

            position = params[:position].to_i
            if position < 1 || position > table.seat_limit
                render json: { error: "Invalid seat position" }, status: :unprocessable_entity
                return
            end

            Seat.transaction do
                # Lock seats for this table to prevent race conditions where two users claim the same seat
                seat = Seat.lock.find_by!(table: table, position: position)

                if Seat.where(table: table, user_id: current_user.id).exists?
                    render json: { error: "You already have a seat at this table" }, status: :conflict
                    raise ActiveRecord::Rollback
                end

                if seat.user_id.present?
                    render json: { error: "Seat already taken" }, status: :conflict
                    raise ActiveRecord::Rollback
                end

                seat.update!(user: current_user)
                table.reload

                TwentyOne::Broadcaster.broadcast_table!(table)

                render json: serialize_table(table), status: :ok  
            end
        end
    end
end
