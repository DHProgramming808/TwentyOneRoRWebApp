module TableSerialization
    private

    def serialize_table(table)
        {
        code: table.code,
        seat_limit: table.seat_limit,
        status: table.status,
        seats: table.seats.order(:position).map do |seat|
            {
            position: seat.position,
            user: seat.user&.name
            }
        end
        }
    end
end