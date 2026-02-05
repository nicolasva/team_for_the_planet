# frozen_string_literal: true

class IndividualService
  def initialize(individual = nil)
    @individual = individual
  end

  # Crée un individu
  def create(params, as_shareholder: false)
    @individual = Individual.new(params)

    ActiveRecord::Base.transaction do
      @individual.save!
      Shareholder.create!(ownerable: @individual) if as_shareholder
    end

    @individual
  rescue ActiveRecord::RecordInvalid
    @individual
  end

  # Met à jour un individu
  def update(params)
    @individual.update(params)
    @individual
  end

  # Supprime un individu
  def destroy
    @individual.destroy!
    true
  rescue ActiveRecord::RecordNotDestroyed
    false
  end

  # Liste tous les individus
  def self.all
    Individual.includes(:shareholder).all
  end

  # Trouve un individu par ID
  def self.find(id)
    Individual.find(id)
  end
end
