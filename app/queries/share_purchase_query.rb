# frozen_string_literal: true

class SharePurchaseQuery
  def initialize(relation = SharePurchase.all)
    @relation = relation
  end

  # Filtre par actionnaire
  def for_shareholder(shareholder)
    @relation = @relation.where(shareholder: shareholder)
    self
  end

  # Filtre par statut
  def by_status(status)
    return self if status.blank?

    @relation = @relation.where(status: status)
    self
  end

  # Filtre les achats confirmés
  def confirmed
    by_status(:confirmed)
  end

  # Filtre les achats en attente
  def pending
    by_status(:pending)
  end

  # Filtre par année (pour les badges millésimes)
  def for_year(year)
    @relation = @relation.where(purchased_at: Date.new(year).all_year)
    self
  end

  # Filtre par plage de dates
  def between_dates(start_date, end_date)
    @relation = @relation.where(purchased_at: start_date..end_date)
    self
  end

  # Filtre par quantité minimum
  def with_minimum_quantity(minimum)
    @relation = @relation.where("quantity >= ?", minimum)
    self
  end

  # Filtre par quantité maximum
  def with_maximum_quantity(maximum)
    @relation = @relation.where("quantity <= ?", maximum)
    self
  end

  # Trie par date d'achat
  def order_by_purchased_at(direction = :desc)
    @relation = @relation.order(purchased_at: direction)
    self
  end

  # Trie par quantité
  def order_by_quantity(direction = :desc)
    @relation = @relation.order(quantity: direction)
    self
  end

  # Trie par date de création
  def order_by_created_at(direction = :desc)
    @relation = @relation.order(created_at: direction)
    self
  end

  # Inclut les associations pour éviter les N+1
  def with_shareholder
    @relation = @relation.includes(shareholder: :ownerable)
    self
  end

  # Calcule le total des parts
  def total_quantity
    @relation.sum(:quantity)
  end

  # Compte le nombre d'achats
  def count
    @relation.count
  end

  # Groupe par année
  def group_by_year
    @relation.group("strftime('%Y', purchased_at)")
  end

  # Retourne la relation finale
  def result
    @relation
  end

  # Méthodes de classe pour un accès rapide
  class << self
    def all_with_shareholder
      new.with_shareholder.order_by_purchased_at.result
    end

    def confirmed_only
      new.confirmed.with_shareholder.order_by_purchased_at.result
    end

    def pending_only
      new.pending.with_shareholder.order_by_purchased_at.result
    end

    def for_year(year)
      new.for_year(year).with_shareholder.order_by_purchased_at.result
    end

    def confirmed_for_year(year)
      new.confirmed.for_year(year).with_shareholder.order_by_purchased_at.result
    end

    def total_confirmed_shares
      new.confirmed.total_quantity
    end

    def total_pending_shares
      new.pending.total_quantity
    end

    def statistics_by_year
      new.confirmed.group_by_year.sum(:quantity)
    end

    def recent(limit = 10)
      new.with_shareholder.order_by_purchased_at(:desc).result.limit(limit)
    end
  end
end
