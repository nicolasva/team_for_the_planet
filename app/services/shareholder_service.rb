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

  # Liste tous les actionnaires
  def self.all
    Shareholder.includes(:ownerable, :share_purchases).all
  end

  # Trouve un actionnaire par ID
  def self.find(id)
    Shareholder.find(id)
  end

  # Individus non encore actionnaires
  def self.individuals_without_shareholder
    Individual.left_joins(:shareholder).where(shareholders: { id: nil })
  end

  # Entreprises non encore actionnaires
  def self.companies_without_shareholder
    Company.left_joins(:shareholder).where(shareholders: { id: nil })
  end
end
