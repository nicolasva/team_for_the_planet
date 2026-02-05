# frozen_string_literal: true

# Seeds pour les individus (personnes physiques)
# Exécuter avec: rake db:seed:individuals

require "faker"

puts "Création des individus..."

10.times do
  Individual.create!(
    first_name: Faker::Name.first_name,
    last_name: Faker::Name.last_name
  )
end

puts "#{Individual.count} individus créés."
