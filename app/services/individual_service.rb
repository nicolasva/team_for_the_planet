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

  # --- Méthodes de classe utilisant IndividualQuery ---

  def self.all
    IndividualQuery.all_with_shareholder_status
  end

  def self.find(id)
    Individual.find(id)
  end

  def self.search(term)
    IndividualQuery.search(term)
  end

  def self.shareholders
    IndividualQuery.shareholders_only
  end

  def self.non_shareholders
    IndividualQuery.non_shareholders_only
  end

  # Retourne le query object pour des requêtes personnalisées
  def self.query
    IndividualQuery.new
  end
end
