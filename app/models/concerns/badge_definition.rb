# frozen_string_literal: true

# Configuration des badges disponibles dans l'application
# Les définitions sont versionnées avec le code (Git)
#
# Pour ajouter une nouvelle catégorie de badges:
# 1. Ajouter une entrée dans CATEGORIES
# 2. Implémenter la logique d'attribution dans BadgeService
#
# Pour ajouter un nouveau badge financier:
# 1. Ajouter une entrée dans CATEGORIES[:financial]
# 2. Le service d'attribution le prendra en compte automatiquement
#
module BadgeDefinition
  extend ActiveSupport::Concern

  CATEGORIES = {
    financial: {
      fourmi: {
        threshold: 1,
        description: "Badge Fourmi - 1 action minimum",
        position: 1
      },
      luciole: {
        threshold: 10,
        description: "Badge Luciole - 10 actions minimum",
        position: 2
      },
      abeille: {
        threshold: 50,
        description: "Badge Abeille - 50 actions minimum",
        position: 3
      }
    },
    vintage: {
      # Les badges vintage sont générés dynamiquement par année
      # Exemple: { "2020" => { description: "Millésime 2020", position: 2020 } }
    }
  }.freeze

  class_methods do
    # Retourne tous les badges d'une catégorie
    def badges_for_category(category)
      CATEGORIES[category.to_sym] || {}
    end

    # Retourne la définition d'un badge spécifique
    def badge_definition(category, badge_key)
      badges_for_category(category)[badge_key.to_sym]
    end

    # Vérifie si un badge existe
    def badge_exists?(category, badge_key)
      return vintage_badge_exists?(badge_key) if category.to_sym == :vintage

      badges_for_category(category).key?(badge_key.to_sym)
    end

    # Retourne tous les badges financiers triés par threshold
    def financial_badges_sorted
      badges_for_category(:financial).sort_by { |_, v| v[:threshold] }
    end

    # Retourne les badges financiers applicables pour un nombre de parts donné
    def applicable_financial_badges(shares_count)
      financial_badges_sorted.select { |_, config| shares_count >= config[:threshold] }
                             .map { |key, _| key }
    end

    # Retourne toutes les catégories disponibles
    def available_categories
      CATEGORIES.keys
    end

    private

    # Les badges vintage sont valides si c'est une année (4 chiffres)
    def vintage_badge_exists?(badge_key)
      badge_key.to_s.match?(/\A\d{4}\z/)
    end
  end
end
