# frozen_string_literal: true

class CompanyQuery
  def initialize(relation = Company.all)
    @relation = relation
  end

  # Recherche par nom
  def search(term)
    return self if term.blank?

    @relation = @relation.where("name LIKE :term", term: "%#{term}%")
    self
  end

  # Filtre les entreprises qui sont actionnaires
  def shareholders
    @relation = @relation.joins(:shareholder)
    self
  end

  # Filtre les entreprises qui ne sont pas actionnaires
  def non_shareholders
    @relation = @relation.left_joins(:shareholder).where(shareholders: { id: nil })
    self
  end

  # Trie par nom
  def order_by_name(direction = :asc)
    @relation = @relation.order(name: direction)
    self
  end

  # Trie par date de création
  def order_by_created_at(direction = :desc)
    @relation = @relation.order(created_at: direction)
    self
  end

  # Inclut les associations pour éviter les N+1
  def with_shareholder
    @relation = @relation.includes(:shareholder)
    self
  end

  # Retourne la relation finale
  def result
    @relation
  end

  # Méthodes de classe pour un accès rapide
  class << self
    def all_with_shareholder_status
      new.with_shareholder.order_by_name.result
    end

    def shareholders_only
      new.shareholders.order_by_name.result
    end

    def non_shareholders_only
      new.non_shareholders.order_by_name.result
    end

    def search(term)
      new.search(term).order_by_name.result
    end
  end
end
