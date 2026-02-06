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

ActiveRecord::Schema[8.0].define(version: 2026_02_05_100004) do
  create_table "companies", force: :cascade do |t|
    t.string "name", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
  end

  create_table "individuals", force: :cascade do |t|
    t.string "first_name", null: false
    t.string "last_name", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
  end

  create_table "share_purchases", force: :cascade do |t|
    t.integer "shareholder_id", null: false
    t.integer "quantity", null: false
    t.date "purchased_at", null: false
    t.integer "status", default: 0, null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["purchased_at"], name: "index_share_purchases_on_purchased_at"
    t.index ["shareholder_id"], name: "index_share_purchases_on_shareholder_id"
    t.index ["status"], name: "index_share_purchases_on_status"
  end

  create_table "shareholder_badges", force: :cascade do |t|
    t.integer "shareholder_id", null: false
    t.string "badge_key", null: false
    t.string "category", null: false
    t.datetime "awarded_at", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["badge_key"], name: "index_shareholder_badges_on_badge_key"
    t.index ["category"], name: "index_shareholder_badges_on_category"
    t.index ["shareholder_id", "badge_key", "category"], name: "idx_unique_shareholder_badge", unique: true
    t.index ["shareholder_id"], name: "index_shareholder_badges_on_shareholder_id"
  end

  create_table "shareholders", force: :cascade do |t|
    t.string "ownerable_type", null: false
    t.integer "ownerable_id", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["ownerable_type", "ownerable_id"], name: "index_shareholders_on_ownerable"
    t.index ["ownerable_type", "ownerable_id"], name: "index_shareholders_on_ownerable_type_and_ownerable_id", unique: true
  end

  add_foreign_key "share_purchases", "shareholders"
  add_foreign_key "shareholder_badges", "shareholders"
end
