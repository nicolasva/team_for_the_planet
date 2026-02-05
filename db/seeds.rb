# frozen_string_literal: true

# Seeds gérés par Seedbank
# Les fichiers de seeds sont dans db/seeds/
#
# Commandes disponibles:
#   rake db:seed                    # Exécute tous les seeds
#   rake db:seed:individuals        # Exécute uniquement individuals
#   rake db:seed:companies          # Exécute uniquement companies
#   rake db:seed:shareholders       # Exécute shareholders (+ dépendances)
#   rake db:seed:share_purchases    # Exécute share_purchases (+ dépendances)
#
# Ordre d'exécution (géré par les dépendances):
#   1. individuals
#   2. companies
#   3. shareholders (dépend de individuals, companies)
#   4. share_purchases (dépend de shareholders)

puts "Seedbank: Les seeds sont dans db/seeds/"
puts "Utilisez 'rake -T db:seed' pour voir les tâches disponibles."
