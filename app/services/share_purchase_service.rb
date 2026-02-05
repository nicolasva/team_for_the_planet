# frozen_string_literal: true

class SharePurchaseService
  def initialize(share_purchase = nil)
    @share_purchase = share_purchase
  end

  # Crée un achat de parts pour un actionnaire
  def create(shareholder, params)
    @share_purchase = shareholder.share_purchases.new(params)
    @share_purchase.save
    @share_purchase
  end

  # Met à jour un achat
  def update(params)
    @share_purchase.update(params)
    @share_purchase
  end

  # Supprime un achat
  def destroy
    @share_purchase.destroy!
    true
  rescue ActiveRecord::RecordNotDestroyed
    false
  end

  # Confirme un achat (après augmentation de capital)
  def confirm
    @share_purchase.confirmed!
    @share_purchase
  end

  # Confirme plusieurs achats en lot
  def self.confirm_batch(purchases)
    purchases.update_all(status: :confirmed)
  end

  # Trouve un achat par ID
  def self.find(id)
    SharePurchase.find(id)
  end

  # Achats par année (pour badges millésimes)
  def self.for_year(year)
    SharePurchase.for_year(year)
  end

  # Achats confirmés par année
  def self.confirmed_for_year(year)
    SharePurchase.confirmed.for_year(year)
  end

  # Statistiques globales
  def self.global_statistics
    {
      total_purchases: SharePurchase.count,
      confirmed_purchases: SharePurchase.confirmed.count,
      pending_purchases: SharePurchase.pending.count,
      total_confirmed_shares: SharePurchase.confirmed.sum(:quantity),
      total_pending_shares: SharePurchase.pending.sum(:quantity)
    }
  end
end
