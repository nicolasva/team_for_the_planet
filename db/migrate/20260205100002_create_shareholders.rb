# frozen_string_literal: true

# Migration pour créer la table des actionnaires
# Utilise une association polymorphique (ownerable) pour lier
# soit à un Individual, soit à une Company
class CreateShareholders < ActiveRecord::Migration[8.0]
  def change
    create_table :shareholders do |t|
      t.references :ownerable, polymorphic: true, null: false

      t.timestamps
    end

    # Index pour optimiser les recherches par propriétaire
    add_index :shareholders, %i[ownerable_type ownerable_id], unique: true
  end
end
