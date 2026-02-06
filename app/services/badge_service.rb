# frozen_string_literal: true

# Service pour l'attribution et la gestion des badges
#
# Utilisation:
#   # Attribuer les badges financiers à un actionnaire
#   BadgeService.new(shareholder).assign_financial_badges
#
#   # Attribuer les badges financiers à tous les actionnaires (après augmentation de capital)
#   BadgeService.assign_financial_badges_to_all
#
#   # Attribuer le badge vintage à un actionnaire
#   BadgeService.new(shareholder).assign_vintage_badge
#
class BadgeService
  include BadgeDefinition

  def initialize(shareholder = nil)
    @shareholder = shareholder
  end

  # --- Méthodes d'instance ---

  # Attribue le badge vintage basé sur l'année du premier achat confirmé
  def assign_vintage_badge
    return nil unless @shareholder

    year = @shareholder.vintage_year
    return nil unless year

    badge_key = year.to_s
    return nil if @shareholder.has_badge?(:vintage, badge_key)

    create_badge(:vintage, badge_key)
  end

  # Attribue tous les badges applicables à l'actionnaire
  def assign_all_badges
    {
      financial: assign_financial_badges,
      vintage: assign_vintage_badge
    }
  end

  # Retourne les badges manquants pour l'actionnaire
  def missing_financial_badges
    return [] unless @shareholder

    shares_count = @shareholder.total_confirmed_shares
    applicable = self.class.applicable_financial_badges(shares_count)
    current = @shareholder.financial_badges.pluck(:badge_key).map(&:to_sym)

    applicable - current
  end

  # Statistiques des badges pour un actionnaire
  def statistics
    return {} unless @shareholder

    {
      total_badges: @shareholder.shareholder_badges.count,
      financial_badges: @shareholder.financial_badges.pluck(:badge_key),
      vintage_badges: @shareholder.vintage_badges.pluck(:badge_key),
      missing_financial: missing_financial_badges
    }
  end

  # --- Méthodes de classe ---

  # Attribue les badges financiers à tous les actionnaires
  # Optimisé pour la performance avec des opérations en lot
  def self.assign_financial_badges_to_all
    awarded_count = 0

    Shareholder.includes(:shareholder_badges, :share_purchases).find_each do |shareholder|
      service = new(shareholder)
      awarded = service.assign_financial_badges
      awarded_count += awarded.size
    end

    awarded_count
  end

  # Attribue les badges vintage à tous les actionnaires
  def self.assign_vintage_badges_to_all
    awarded_count = 0

    Shareholder.includes(:shareholder_badges, :share_purchases).find_each do |shareholder|
      service = new(shareholder)
      badge = service.assign_vintage_badge
      awarded_count += 1 if badge&.persisted?
    end

    awarded_count
  end

  # Attribue tous les badges à tous les actionnaires
  def self.assign_all_badges_to_all
    {
      financial: assign_financial_badges_to_all,
      vintage: assign_vintage_badges_to_all
    }
  end

  # Attribue les badges financiers en fonction du nombre de parts confirmées
  # Les badges sont cumulatifs: 50 parts = fourmi + luciole + abeille
  def assign_financial_badges
    return [] unless @shareholder

    shares_count = @shareholder.total_confirmed_shares
    applicable_badges = self.class.applicable_financial_badges(shares_count)

    awarded = []
    applicable_badges.each do |badge_key|
      next if @shareholder.has_badge?(:financial, badge_key)

      badge = create_badge(:financial, badge_key)
      awarded << badge if badge.persisted?
    end

    awarded
  end

  # Attribution en masse optimisée (utilise insert_all pour la performance)
  # À utiliser lors d'une augmentation de capital importante
  def self.bulk_assign_financial_badges(shareholder_ids = nil)
    scope = shareholder_ids ? Shareholder.where(id: shareholder_ids) : Shareholder.all

    badges_to_insert = []
    now = Time.current

    scope.includes(:shareholder_badges, :share_purchases).find_each do |shareholder|
      shares_count = shareholder.total_confirmed_shares
      applicable = applicable_financial_badges(shares_count)
      existing = shareholder.financial_badges.pluck(:badge_key).map(&:to_sym)
      missing = applicable - existing

      missing.each do |badge_key|
        badges_to_insert << {
          shareholder_id: shareholder.id,
          badge_key: badge_key.to_s,
          category: "financial",
          awarded_at: now,
          created_at: now,
          updated_at: now
        }
      end
    end

    return 0 if badges_to_insert.empty?

    ShareholderBadge.insert_all(badges_to_insert)
    badges_to_insert.size
  end

  # Retourne le query object pour des requêtes personnalisées
  def self.query
    BadgeQuery.new
  end

  private

  def create_badge(category, badge_key)
    @shareholder.shareholder_badges.create(
      category: category,
      badge_key: badge_key.to_s,
      awarded_at: Time.current
    )
  end
end
