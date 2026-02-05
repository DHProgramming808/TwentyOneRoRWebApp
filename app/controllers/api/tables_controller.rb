module Api
    class TablesController < BaseController
        include TableSerialization

        before_action :authenticate_user!

        def create
            seat_limit = params.fetch(:seat_limit, 7).to_i
            table = Table.create!(seat_limit: seat_limit)

            TableMembership.create!(table: table, user: current_user)
            ensure_seats!(table)

            TwentyOne::Broadcaster.broadcast_table!(table)

            render json: serialize_table(table), status: :created
        end

        def join
            code = params.require(:code).to_s.upcase
            table = Table.find_by!(code: code)

            TableMembership.find_or_create_by!(table: table, user: current_user)
            ensure_seats!(table)

            TwentyOne::Broadcaster.broadcast_table!(table)

            render json: serialize_table(table), status: :ok
        end

        def show
            table = Table.find_by!(code: params[:code].to_s.upcase)
            render json: serialize_table(table), status: :ok
        end

        private

        def ensure_seats!(table)
            return unless table.seats.empty?

            (1..table.seat_limit).each do |pos|
                table.seats.create!(position: pos)
            end
        end
    end
end
