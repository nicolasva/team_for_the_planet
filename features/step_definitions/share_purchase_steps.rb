# frozen_string_literal: true

Etantdonné("un actionnaire existant") do
  @shareholder = create(:shareholder)
end

Etantdonné("un achat de {int} parts en attente") do |quantity|
  @purchase = create(:share_purchase, shareholder: @shareholder, quantity: quantity, status: :pending)
end

Etantdonné("un achat effectué en {int}") do |year|
  instance_variable_set("@purchase_#{year}",
    create(:share_purchase, shareholder: @shareholder, purchased_at: Date.new(year, 6, 15)))
end

Quand("un achat de {int} parts est effectué le {string}") do |quantity, date|
  @purchase = build(:share_purchase, shareholder: @shareholder, quantity: quantity, purchased_at: Date.parse(date))
end

Quand("un achat sans quantité est effectué") do
  @purchase = build(:share_purchase, shareholder: @shareholder, quantity: nil)
end

Quand("un achat de {int} parts est effectué") do |quantity|
  @purchase = build(:share_purchase, shareholder: @shareholder, quantity: quantity)
end

Quand("un achat de {int} parts est effectué sans date") do |quantity|
  @purchase = build(:share_purchase, shareholder: @shareholder, quantity: quantity, purchased_at: nil)
end

Quand("l'achat est confirmé") do
  @purchase.confirmed!
end

Quand("je filtre les achats de l'année {int}") do |year|
  @filtered_purchases = SharePurchase.for_year(year)
end

Alors("l'achat doit être valide") do
  expect(@purchase).to be_valid
end

Alors("l'achat ne doit pas être valide") do
  expect(@purchase).not_to be_valid
end

Alors("l'achat doit être en attente par défaut") do
  @purchase.save!
  expect(@purchase).to be_pending
end

Alors("l'achat doit avoir le statut confirmé") do
  expect(@purchase).to be_confirmed
end

Alors("je dois obtenir uniquement l'achat de {int}") do |year|
  expected_purchase = instance_variable_get("@purchase_#{year}")
  expect(@filtered_purchases).to contain_exactly(expected_purchase)
end
