# frozen_string_literal: true

class CreateShareholderBadges < ActiveRecord::Migration[8.0]
  def change
    create_table :shareholder_badges do |t|
      t.references :shareholder, null: false, foreign_key: true
      t.string :badge_key, null: false
      t.string :category, null: false
      t.datetime :awarded_at, null: false

      t.timestamps
    end

    add_index :shareholder_badges, :badge_key
    add_index :shareholder_badges, :category
    add_index :shareholder_badges, %i[shareholder_id badge_key category], unique: true, name: "idx_unique_shareholder_badge"
  end
end
