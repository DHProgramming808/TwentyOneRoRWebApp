class CreateTables < ActiveRecord::Migration[8.1]
  def change
    create_table :tables do |t|
      t.string :code
      t.integer :seat_limit
      t.string :status

      t.timestamps
    end
    add_index :tables, :code, unique: true
  end
end
