# frozen_string_literal: true

# Migration pour créer la table des achats de parts sociales
# - shareholder_id : FK vers l'actionnaire
# - quantity : nombre de parts achetées
# - purchased_at : date d'achat (pour les badges millésimes)
# - status : pending (en attente) ou confirmed (après augmentation de capital)
class CreateSharePurchases < ActiveRecord::Migration[8.0]
  def change
    create_table :share_purchases do |t|
      t.references :shareholder, null: false, foreign_key: true
      t.integer :quantity, null: false
      t.date :purchased_at, null: false
      t.integer :status, null: false, default: 0

      t.timestamps
    end

    # Index pour optimiser les requêtes par date (badges millésimes)
    add_index :share_purchases, :purchased_at
    # Index pour optimiser les requêtes par statut
    add_index :share_purchases, :status
  end
end
