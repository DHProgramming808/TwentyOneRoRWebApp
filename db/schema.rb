# This file is auto-generated from the current state of the database. Instead
# of editing this file, please use the migrations feature of Active Record to
# incrementally modify your database, and then regenerate this schema definition.
#
# This file is the source Rails uses to define your schema when running `bin/rails
# db:schema:load`. When creating a new database, `bin/rails db:schema:load` tends to
# be faster and is potentially less error prone than running all of your
# migrations from scratch. Old migrations may fail to apply correctly if those
# migrations use external dependencies or application code.
#
# It's strongly recommended that you check this file into your version control system.

ActiveRecord::Schema[8.1].define(version: 2026_02_05_125236) do
  # These are extensions that must be enabled in order to support this database
  enable_extension "pg_catalog.plpgsql"

  create_table "seats", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.integer "position"
    t.bigint "table_id", null: false
    t.datetime "updated_at", null: false
    t.bigint "user_id"
    t.index ["table_id"], name: "index_seats_on_table_id"
    t.index ["user_id"], name: "index_seats_on_user_id"
  end

  create_table "table_games", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.integer "current_position"
    t.string "phase"
    t.datetime "started_at"
    t.jsonb "state"
    t.bigint "table_id", null: false
    t.datetime "turn_ends_at"
    t.datetime "updated_at", null: false
    t.index ["table_id"], name: "index_table_games_on_table_id"
  end

  create_table "table_memberships", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.bigint "table_id", null: false
    t.datetime "updated_at", null: false
    t.bigint "user_id", null: false
    t.index ["table_id"], name: "index_table_memberships_on_table_id"
    t.index ["user_id"], name: "index_table_memberships_on_user_id"
  end

  create_table "tables", force: :cascade do |t|
    t.string "code"
    t.datetime "created_at", null: false
    t.integer "seat_limit"
    t.string "status"
    t.datetime "updated_at", null: false
    t.index ["code"], name: "index_tables_on_code", unique: true
  end

  create_table "users", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.string "name"
    t.string "password_digest"
    t.datetime "updated_at", null: false
    t.index ["name"], name: "index_users_on_name", unique: true
  end

  add_foreign_key "seats", "tables"
  add_foreign_key "seats", "users"
  add_foreign_key "table_games", "tables"
  add_foreign_key "table_memberships", "tables"
  add_foreign_key "table_memberships", "users"
end
