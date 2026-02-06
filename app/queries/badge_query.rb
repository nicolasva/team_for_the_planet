# frozen_string_literal: true

# Query object pour les requêtes liées aux badges
#
# Utilisation:
#   BadgeQuery.shareholders_with_badge(:financial, :abeille)
#   BadgeQuery.shareholders_without_badge(:financial, :fourmi)
#   BadgeQuery.statistics_by_badge
#
class BadgeQuery
  def initialize(relation = ShareholderBadge.all)
    @relation = relation
  end

  # --- Méthodes de classe (raccourcis) ---

  # Tous les badges avec actionnaire préchargé
  def self.all_with_shareholder
    ShareholderBadge.includes(shareholder: :ownerable).order(awarded_at: :desc)
  end

  # Badges d'une catégorie spécifique
  def self.by_category(category)
    ShareholderBadge.where(category: category)
  end

  # Badges financiers uniquement
  def self.financial_only
    ShareholderBadge.financial.includes(shareholder: :ownerable)
  end

  # Badges vintage uniquement
  def self.vintage_only
    ShareholderBadge.vintage.includes(shareholder: :ownerable)
  end

  # Actionnaires possédant un badge spécifique
  def self.shareholders_with_badge(category, badge_key)
    Shareholder.joins(:shareholder_badges)
               .where(shareholder_badges: { category: category, badge_key: badge_key.to_s })
               .distinct
  end

  # Actionnaires ne possédant PAS un badge spécifique
  def self.shareholders_without_badge(category, badge_key)
    Shareholder.where.not(
      id: ShareholderBadge.where(category: category, badge_key: badge_key.to_s).select(:shareholder_id)
    )
  end

  # Actionnaires ayant au moins un badge
  def self.shareholders_with_any_badge
    Shareholder.joins(:shareholder_badges).distinct
  end

  # Actionnaires sans aucun badge
  def self.shareholders_without_badges
    Shareholder.left_joins(:shareholder_badges)
               .where(shareholder_badges: { id: nil })
  end

  # Badges attribués récemment
  def self.recently_awarded(limit = 10)
    ShareholderBadge.includes(shareholder: :ownerable)
                    .order(awarded_at: :desc)
                    .limit(limit)
  end

  # Badges attribués dans une période
  def self.awarded_between(start_date, end_date)
    ShareholderBadge.where(awarded_at: start_date..end_date)
  end

  # Statistiques par badge
  def self.statistics_by_badge
    ShareholderBadge.group(:category, :badge_key).count
  end

  # Statistiques par catégorie
  def self.statistics_by_category
    ShareholderBadge.group(:category).count
  end

  # Nombre total de badges attribués
  def self.total_count
    ShareholderBadge.count
  end

  # Compte les actionnaires par badge financier
  def self.shareholders_count_by_financial_badge
    ShareholderBadge.financial
                    .group(:badge_key)
                    .count
  end

  # Compte les actionnaires par année vintage
  def self.shareholders_count_by_vintage_year
    ShareholderBadge.vintage
                    .group(:badge_key)
                    .count
                    .sort_by { |year, _| year.to_i }
                    .to_h
  end

  # --- Méthodes d'instance (chainables) ---

  def by_category(category)
    @relation = @relation.where(category: category)
    self
  end

  def by_badge_key(badge_key)
    @relation = @relation.where(badge_key: badge_key.to_s)
    self
  end

  def awarded_after(date)
    @relation = @relation.where("awarded_at >= ?", date)
    self
  end

  def awarded_before(date)
    @relation = @relation.where("awarded_at <= ?", date)
    self
  end

  def order_by_awarded_at(direction = :desc)
    @relation = @relation.order(awarded_at: direction)
    self
  end

  def limit(count)
    @relation = @relation.limit(count)
    self
  end

  def to_relation
    @relation
  end

  def to_a
    @relation.to_a
  end
end
