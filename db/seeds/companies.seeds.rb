# frozen_string_literal: true

# Seeds pour les entreprises (personnes morales)
# Exécuter avec: rake db:seed:companies

require "faker"

puts "Création des entreprises..."

5.times do
  Company.create!(
    name: Faker::Company.name
  )
end

puts "#{Company.count} entreprises créées."
