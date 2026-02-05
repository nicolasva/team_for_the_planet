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

  # --- Méthodes de classe utilisant SharePurchaseQuery ---

  def self.all
    SharePurchaseQuery.all_with_shareholder
  end

  def self.find(id)
    SharePurchase.find(id)
  end

  def self.confirmed
    SharePurchaseQuery.confirmed_only
  end

  def self.pending
    SharePurchaseQuery.pending_only
  end

  def self.for_year(year)
    SharePurchaseQuery.for_year(year)
  end

  def self.confirmed_for_year(year)
    SharePurchaseQuery.confirmed_for_year(year)
  end

  def self.recent(limit = 10)
    SharePurchaseQuery.recent(limit)
  end

  # Confirme plusieurs achats en lot
  def self.confirm_batch(purchases)
    purchases.update_all(status: :confirmed)
  end

  # Statistiques globales
  def self.global_statistics
    {
      total_purchases: SharePurchase.count,
      confirmed_purchases: SharePurchase.confirmed.count,
      pending_purchases: SharePurchase.pending.count,
      total_confirmed_shares: SharePurchaseQuery.total_confirmed_shares,
      total_pending_shares: SharePurchaseQuery.total_pending_shares
    }
  end

  # Statistiques par année
  def self.statistics_by_year
    SharePurchaseQuery.statistics_by_year
  end

  # Retourne le query object pour des requêtes personnalisées
  def self.query
    SharePurchaseQuery.new
  end
end
