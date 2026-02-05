class MakeSeatUserOptional < ActiveRecord::Migration[8.1]
  def change
    change_column_null :seats, :user_id, true # TODO remove this relationship once auth is properly implemented
  end
end