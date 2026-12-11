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

ActiveRecord::Schema[8.1].define(version: 2026_12_12_000000) do
  # These are extensions that must be enabled in order to support this database
  enable_extension "pg_catalog.plpgsql"

  create_table "registrations", force: :cascade do |t|
    t.bigint "shift_id", null: false
    t.bigint "user_id", null: false
    t.string "status", limit: 12, null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["shift_id", "status", "created_at", "id"], name: "registrations_queue_order"
    t.index ["shift_id", "user_id"], name: "index_registrations_on_shift_id_and_user_id", unique: true
    t.index ["user_id"], name: "index_registrations_on_user_id"
    t.check_constraint "status::text = ANY (ARRAY['confirmed'::character varying, 'waitlisted'::character varying]::text[])", name: "registration_known_status"
  end

  create_table "shifts", force: :cascade do |t|
    t.bigint "coordinator_id", null: false
    t.string "title", limit: 100, null: false
    t.string "title_tr", limit: 100
    t.text "description", null: false
    t.text "description_tr"
    t.string "location", limit: 120, null: false
    t.string "location_tr", limit: 120
    t.string "category", limit: 16, null: false
    t.datetime "starts_at", null: false
    t.datetime "ends_at", null: false
    t.integer "capacity", null: false
    t.string "demo_key"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["coordinator_id"], name: "index_shifts_on_coordinator_id"
    t.index ["demo_key"], name: "index_shifts_on_demo_key", unique: true
    t.index ["starts_at"], name: "index_shifts_on_starts_at"
    t.check_constraint "capacity >= 1 AND capacity <= 100", name: "shift_valid_capacity"
    t.check_constraint "category::text = ANY (ARRAY['food'::character varying, 'outdoors'::character varying, 'community'::character varying]::text[])", name: "shift_known_category"
    t.check_constraint "ends_at > starts_at", name: "shift_valid_times"
  end

  create_table "users", force: :cascade do |t|
    t.string "name", limit: 100, null: false
    t.string "email", limit: 254, null: false
    t.string "password_digest", null: false
    t.string "role", limit: 20, null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["email"], name: "index_users_on_email", unique: true
    t.check_constraint "role::text = ANY (ARRAY['coordinator'::character varying, 'volunteer'::character varying]::text[])", name: "user_known_role"
  end

  add_foreign_key "registrations", "shifts"
  add_foreign_key "registrations", "users"
  add_foreign_key "shifts", "users", column: "coordinator_id"
end
