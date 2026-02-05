# frozen_string_literal: true

class IndividualQuery
  def initialize(relation = Individual.all)
    @relation = relation
  end

  # Recherche par nom complet (prénom ou nom)
  def search(term)
    return self if term.blank?

    @relation = @relation.where(
      "first_name LIKE :term OR last_name LIKE :term",
      term: "%#{term}%"
    )
    self
  end

  # Filtre les individus qui sont actionnaires
  def shareholders
    @relation = @relation.joins(:shareholder)
    self
  end

  # Filtre les individus qui ne sont pas actionnaires
  def non_shareholders
    @relation = @relation.left_joins(:shareholder).where(shareholders: { id: nil })
    self
  end

  # Trie par nom
  def order_by_name(direction = :asc)
    @relation = @relation.order(last_name: direction, first_name: direction)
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
