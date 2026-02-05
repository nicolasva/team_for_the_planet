# frozen_string_literal: true

# Représente un achat de parts sociales par un actionnaire
# - status "pending" : achat en attente d'officialisation
# - status "confirmed" : achat officialisé après augmentation de capital
class SharePurchase < ApplicationRecord
  belongs_to :shareholder

  enum :status, { pending: 0, confirmed: 1 }

  validates :quantity, presence: true, numericality: { greater_than: 0, only_integer: true }
  validates :purchased_at, presence: true
  validates :status, presence: true

  # Scope pour les achats d'une année donnée (badges millésimes)
  scope :for_year, ->(year) { where(purchased_at: Date.new(year).all_year) }
end
