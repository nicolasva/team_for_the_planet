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

  # Liste toutes les entreprises
  def self.all
    Company.includes(:shareholder).all
  end

  # Trouve une entreprise par ID
  def self.find(id)
    Company.find(id)
  end
end
