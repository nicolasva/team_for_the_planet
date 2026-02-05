# frozen_string_literal: true

# Migration pour créer la table des personnes physiques (individus)
# Champs minimaux : nom et prénom
class CreateIndividuals < ActiveRecord::Migration[8.0]
  def change
    create_table :individuals do |t|
      t.string :first_name, null: false
      t.string :last_name, null: false

      t.timestamps
    end
  end
end
