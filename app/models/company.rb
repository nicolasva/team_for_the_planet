# frozen_string_literal: true

# Représente une personne morale (entreprise) pouvant devenir actionnaire
class Company < ApplicationRecord
  has_one :shareholder, as: :ownerable, dependent: :destroy

  validates :name, presence: true
end
