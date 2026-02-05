class CreateSeats < ActiveRecord::Migration[8.1]
  def change
    create_table :seats do |t|
      t.references :table, null: false, foreign_key: true
      t.references :user, null: false, foreign_key: true
      t.integer :position

      t.timestamps
    end
  end
end
