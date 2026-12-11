class CreateRoster < ActiveRecord::Migration[8.1]
  def change
    create_table :users do |t|
      t.string :name, null: false, limit: 100
      t.string :email, null: false, limit: 254
      t.string :password_digest, null: false
      t.string :role, null: false, limit: 20
      t.timestamps
      t.index :email, unique: true
      t.check_constraint "role IN ('coordinator', 'volunteer')", name: "user_known_role"
    end

    create_table :shifts do |t|
      t.references :coordinator, null: false, foreign_key: { to_table: :users }
      t.string :title, null: false, limit: 100
      t.string :title_tr, limit: 100
      t.text :description, null: false
      t.text :description_tr
      t.string :location, null: false, limit: 120
      t.string :location_tr, limit: 120
      t.string :category, null: false, limit: 16
      t.datetime :starts_at, null: false
      t.datetime :ends_at, null: false
      t.integer :capacity, null: false
      t.string :demo_key
      t.timestamps
      t.index :starts_at
      t.index :demo_key, unique: true
      t.check_constraint "ends_at > starts_at", name: "shift_valid_times"
      t.check_constraint "capacity BETWEEN 1 AND 100", name: "shift_valid_capacity"
      t.check_constraint "category IN ('food', 'outdoors', 'community')", name: "shift_known_category"
    end

    create_table :registrations do |t|
      t.references :shift, null: false, foreign_key: true, index: false
      t.references :user, null: false, foreign_key: true
      t.string :status, null: false, limit: 12
      t.timestamps
      t.index [ :shift_id, :user_id ], unique: true
      t.index [ :shift_id, :status, :created_at, :id ], name: "registrations_queue_order"
      t.check_constraint "status IN ('confirmed', 'waitlisted')", name: "registration_known_status"
    end
  end
end
