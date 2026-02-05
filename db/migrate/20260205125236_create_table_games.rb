class CreateTableGames < ActiveRecord::Migration[8.1]
  def change
    create_table :table_games do |t|
      t.references :table, null: false, foreign_key: true
      t.string :phase
      t.jsonb :state
      t.integer :current_position
      t.datetime :turn_ends_at
      t.datetime :started_at

      t.timestamps
    end
  end
end
