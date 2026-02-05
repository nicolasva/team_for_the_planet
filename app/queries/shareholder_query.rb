# frozen_string_literal: true

class ShareholderQuery
  def initialize(relation = Shareholder.all)
    @relation = relation
  end

  # Filtre par type (Individual ou Company)
  def by_type(type)
    return self if type.blank?

    @relation = @relation.where(ownerable_type: type)
    self
  end

  # Filtre les actionnaires individus
  def individuals
    by_type("Individual")
  end

  # Filtre les actionnaires entreprises
  def companies
    by_type("Company")
  end

  # Filtre par nombre minimum de parts confirmées
  def with_minimum_shares(minimum)
    @relation = @relation
      .joins(:share_purchases)
      .where(share_purchases: { status: :confirmed })
      .group("shareholders.id")
      .having("SUM(share_purchases.quantity) >= ?", minimum)
    self
  end

  # Filtre les actionnaires ayant acheté durant une année spécifique
  def with_purchases_in_year(year)
    @relation = @relation
      .joins(:share_purchases)
      .where(share_purchases: { purchased_at: Date.new(year).all_year })
      .distinct
    self
  end

  # Filtre les actionnaires avec des achats en attente
  def with_pending_purchases
    @relation = @relation
      .joins(:share_purchases)
      .where(share_purchases: { status: :pending })
      .distinct
    self
  end

  # Filtre les actionnaires avec uniquement des achats confirmés
  def fully_confirmed
    pending_ids = Shareholder
      .joins(:share_purchases)
      .where(share_purchases: { status: :pending })
      .distinct
      .pluck(:id)

    @relation = @relation
      .joins(:share_purchases)
      .where.not(id: pending_ids)
      .distinct
    self
  end

  # Trie par nombre total de parts confirmées
  def order_by_total_shares(direction = :desc)
    @relation = @relation
      .left_joins(:share_purchases)
      .group("shareholders.id")
      .order(Arel.sql("SUM(CASE WHEN share_purchases.status = 1 THEN share_purchases.quantity ELSE 0 END) #{direction}"))
    self
  end

  # Trie par date de création
  def order_by_created_at(direction = :desc)
    @relation = @relation.order(created_at: direction)
    self
  end

  # Inclut les associations pour éviter les N+1
  def with_associations
    @relation = @relation.includes(:ownerable, :share_purchases)
    self
  end

  # Retourne la relation finale
  def result
    @relation
  end

  # Méthodes de classe pour un accès rapide
  class << self
    def all_with_associations
      new.with_associations.result
    end

    def individuals_only
      new.individuals.with_associations.result
    end

    def companies_only
      new.companies.with_associations.result
    end

    def top_shareholders(limit = 10)
      new.order_by_total_shares(:desc).with_associations.result.limit(limit)
    end

    def by_vintage_year(year)
      new.with_purchases_in_year(year).with_associations.result
    end

    def with_minimum_shares(minimum)
      new.with_minimum_shares(minimum).with_associations.result
    end
  end
end
