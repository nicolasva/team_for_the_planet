# frozen_string_literal: true

# Seeds pour les achats de parts sociales
# Dépend de: shareholders
# Exécuter avec: rake db:seed:share_purchases

require "faker"

after :shareholders do
  puts "Création des achats de parts sociales..."

  # Années disponibles pour les badges millésimes
  available_years = (2021..2025).to_a

  Shareholder.find_each do |shareholder|
    # Chaque actionnaire a entre 1 et 5 achats
    purchase_count = Faker::Number.between(from: 1, to: 5)

    purchase_count.times do
      year = available_years.sample
      month = Faker::Number.between(from: 1, to: 12)
      day = Faker::Number.between(from: 1, to: 28)

      SharePurchase.create!(
        shareholder: shareholder,
        quantity: Faker::Number.between(from: 1, to: 100),
        purchased_at: Date.new(year, month, day),
        status: Faker::Boolean.boolean(true_ratio: 0.7) ? :confirmed : :pending
      )
    end
  end

  confirmed_count = SharePurchase.confirmed.count
  pending_count = SharePurchase.pending.count
  total_shares = SharePurchase.confirmed.sum(:quantity)

  puts "#{SharePurchase.count} achats créés (#{confirmed_count} confirmés, #{pending_count} en attente)."
  puts "Total des parts confirmées: #{total_shares}"
end
