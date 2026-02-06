# frozen_string_literal: true

class ShareholderBadge < ApplicationRecord
  include BadgeDefinition

  belongs_to :shareholder

  validates :badge_key, presence: true
  validates :category, presence: true
  validates :awarded_at, presence: true
  validates :badge_key, uniqueness: { scope: %i[shareholder_id category] }
  validate :badge_must_exist

  scope :financial, -> { where(category: :financial) }
  scope :vintage, -> { where(category: :vintage) }
  scope :by_category, ->(category) { where(category: category) }
  scope :recent, ->(limit = 10) { order(awarded_at: :desc).limit(limit) }

  # Retourne la description du badge
  def description
    definition = self.class.badge_definition(category, badge_key)
    return definition[:description] if definition

    # Pour les badges vintage
    "Millésime #{badge_key}" if category.to_s == "vintage"
  end

  # Retourne le seuil du badge (pour les badges financiers)
  def threshold
    definition = self.class.badge_definition(category, badge_key)
    definition&.dig(:threshold)
  end

  # Retourne la position pour l'affichage
  def position
    definition = self.class.badge_definition(category, badge_key)
    return definition[:position] if definition

    # Pour les badges vintage, la position est l'année
    badge_key.to_i if category.to_s == "vintage"
  end

  private

  def badge_must_exist
    return if category.blank? || badge_key.blank?

    unless self.class.badge_exists?(category, badge_key)
      errors.add(:badge_key, "n'existe pas dans la catégorie #{category}")
    end
  end
end
