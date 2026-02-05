# frozen_string_literal: true

# Représente un actionnaire de Team For The Planet
# Peut être soit un Individual (personne physique), soit une Company (personne morale)
# via l'association polymorphique "ownerable"
class Shareholder < ApplicationRecord
  belongs_to :ownerable, polymorphic: true
  has_many :share_purchases, dependent: :destroy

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
end
