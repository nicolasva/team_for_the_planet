# frozen_string_literal: true

# Représente une personne physique pouvant devenir actionnaire
class Individual < ApplicationRecord
  has_one :shareholder, as: :ownerable, dependent: :destroy

  validates :first_name, presence: true
  validates :last_name, presence: true

  # Retourne le nom complet de l'individu
  def full_name
    "#{first_name} #{last_name}"
  end
end
