class CreateTableMemberships < ActiveRecord::Migration[8.1]
  def change
    create_table :table_memberships do |t|
      t.references :table, null: false, foreign_key: true
      t.references :user, null: false, foreign_key: true

      t.timestamps
    end
  end
end
