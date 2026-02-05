# frozen_string_literal: true

# Seeds pour les actionnaires
# Dépend de: individuals, companies
# Exécuter avec: rake db:seed:shareholders

after :individuals, :companies do
  puts "Création des actionnaires..."

  # Créer des actionnaires pour tous les individus
  Individual.find_each do |individual|
    Shareholder.find_or_create_by!(ownerable: individual)
  end

  # Créer des actionnaires pour toutes les entreprises
  Company.find_each do |company|
    Shareholder.find_or_create_by!(ownerable: company)
  end

  puts "#{Shareholder.count} actionnaires créés."
end
