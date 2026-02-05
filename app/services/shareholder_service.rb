# frozen_string_literal: true

class ShareholderService
  def initialize(shareholder = nil)
    @shareholder = shareholder
  end

  # Crée un actionnaire à partir d'un individu
  def create_from_individual(individual)
    @shareholder = Shareholder.new(ownerable: individual)
    @shareholder.save
    @shareholder
  end

  # Crée un actionnaire à partir d'une entreprise
  def create_from_company(company)
    @shareholder = Shareholder.new(ownerable: company)
    @shareholder.save
    @shareholder
  end

  # Crée un actionnaire à partir d'un ownerable (Individual ou Company)
  def create(ownerable)
    @shareholder = Shareholder.new(ownerable: ownerable)
    @shareholder.save
    @shareholder
  end

  # Supprime un actionnaire
  def destroy
    @shareholder.destroy!
    true
  rescue ActiveRecord::RecordNotDestroyed
    false
  end

  # Statistiques d'un actionnaire
  def statistics
    {
      total_purchases: @shareholder.share_purchases.count,
      confirmed_shares: @shareholder.total_confirmed_shares,
      pending_shares: @shareholder.share_purchases.pending.sum(:quantity),
      first_purchase_date: @shareholder.share_purchases.minimum(:purchased_at),
      last_purchase_date: @shareholder.share_purchases.maximum(:purchased_at)
    }
  end

  # --- Méthodes de classe utilisant ShareholderQuery ---

  def self.all
    ShareholderQuery.all_with_associations
  end

  def self.find(id)
    Shareholder.find(id)
  end

  def self.individuals_only
    ShareholderQuery.individuals_only
  end

  def self.companies_only
    ShareholderQuery.companies_only
  end

  def self.top_shareholders(limit = 10)
    ShareholderQuery.top_shareholders(limit)
  end

  def self.by_vintage_year(year)
    ShareholderQuery.by_vintage_year(year)
  end

  def self.with_minimum_shares(minimum)
    ShareholderQuery.with_minimum_shares(minimum)
  end

  # Individus non encore actionnaires (utilise IndividualQuery)
  def self.individuals_without_shareholder
    IndividualQuery.non_shareholders_only
  end

  # Entreprises non encore actionnaires (utilise CompanyQuery)
  def self.companies_without_shareholder
    CompanyQuery.non_shareholders_only
  end

  # Retourne le query object pour des requêtes personnalisées
  def self.query
    ShareholderQuery.new
  end
end
