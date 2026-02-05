# frozen_string_literal: true

class CompanyService
  def initialize(company = nil)
    @company = company
  end

  # Crée une entreprise
  def create(params, as_shareholder: false)
    @company = Company.new(params)

    ActiveRecord::Base.transaction do
      @company.save!
      Shareholder.create!(ownerable: @company) if as_shareholder
    end

    @company
  rescue ActiveRecord::RecordInvalid
    @company
  end

  # Met à jour une entreprise
  def update(params)
    @company.update(params)
    @company
  end

  # Supprime une entreprise
  def destroy
    @company.destroy!
    true
  rescue ActiveRecord::RecordNotDestroyed
    false
  end

  # --- Méthodes de classe utilisant CompanyQuery ---

  def self.all
    CompanyQuery.all_with_shareholder_status
  end

  def self.find(id)
    Company.find(id)
  end

  def self.search(term)
    CompanyQuery.search(term)
  end

  def self.shareholders
    CompanyQuery.shareholders_only
  end

  def self.non_shareholders
    CompanyQuery.non_shareholders_only
  end

  # Retourne le query object pour des requêtes personnalisées
  def self.query
    CompanyQuery.new
  end
end
