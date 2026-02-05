# frozen_string_literal: true

# Migration pour créer la table des personnes morales (entreprises)
# Champs minimaux : raison sociale
class CreateCompanies < ActiveRecord::Migration[8.0]
  def change
    create_table :companies do |t|
      t.string :name, null: false

      t.timestamps
    end
  end
end
