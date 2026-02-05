module Api
    class TablesController < BaseController
        before_action :ensure_user!

        def create
            seat_limit = params.fetch(:seat_limit, 7).to_i
            table = Table.create!(seat_limit: seat_limit)

            TableMembership.create!(table: table, user: @current_user)
            ensure_seats!(table)

            render json: serialize_table(table), status: :created
        end

        def join
            code = params.require(:code)
            table = Table.find_by!(code: code)

            TableMembership.find_or_create_by!(table: table, user: @current_user)
            ensure_seats!(table)

            render json: serialize_table(table), status: :ok # TODO check if this is the right return
        end

        def show
            table = Table.find_by!(code: params[:id].to_s.upcase)
            render json: serialize_table(table), status: :ok
        end


        private

        # TEMP: creats a guest user per request if no user is logged in
        # TODO replace with proper auth (JWT)
        def ensure_user!
            @current_user ||= User.create!(
                name: "Guest #{SecureRandom.hex(3)}",
                password: SecureRandom.hex(8)
            )
        end

        def ensure_seats!(table)
            return unless table.seats.empty?

            (1..table.seat_limit).each do |pos|
                table.seats.create!(position: pos)
            end
        end

        def serialize_table(table)
            {
                code: table.code,
                seat_limit: table.seat_limit,
                status: table.status,
                seats: table.seats.order(:position).map { |seat|
                    {
                        position: seat.position,
                        user: seat.user&.name
                    }

                }
            }
        end
    end
end
