# frozen_string_literal: true

# Représente un actionnaire de Team For The Planet
# Peut être soit un Individual (personne physique), soit une Company (personne morale)
# via l'association polymorphique "ownerable"
class Shareholder < ApplicationRecord
  belongs_to :ownerable, polymorphic: true
  has_many :share_purchases, dependent: :destroy
  has_many :shareholder_badges, dependent: :destroy

  # Délègue l'affichage du nom au propriétaire
  def display_name
    case ownerable
    when Individual
      ownerable.full_name
    when Company
      ownerable.name
    end
  end

  # Calcule le nombre total de parts confirmées
  def total_confirmed_shares
    share_purchases.confirmed.sum(:quantity)
  end

  # Retourne les badges financiers de l'actionnaire
  def financial_badges
    shareholder_badges.financial
  end

  # Retourne les badges vintage de l'actionnaire
  def vintage_badges
    shareholder_badges.vintage
  end

  # Vérifie si l'actionnaire possède un badge spécifique
  def has_badge?(category, badge_key)
    shareholder_badges.exists?(category: category, badge_key: badge_key)
  end

  # Retourne l'année du premier achat confirmé (pour badge vintage)
  def vintage_year
    share_purchases.confirmed.minimum(:purchased_at)&.year
  end
end
