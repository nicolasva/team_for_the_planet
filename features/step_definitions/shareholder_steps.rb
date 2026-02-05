# frozen_string_literal: true

Etantdonné("un actionnaire individu {string} {string}") do |first_name, last_name|
  individual = create(:individual, first_name: first_name, last_name: last_name)
  @shareholder = create(:shareholder, ownerable: individual)
end

Etantdonné("un actionnaire entreprise {string}") do |name|
  company = create(:company, name: name)
  @company_shareholder = create(:shareholder, ownerable: company)
end

Etantdonné("que l'actionnaire a acheté {int} parts confirmées") do |quantity|
  create(:share_purchase, :confirmed, shareholder: @shareholder, quantity: quantity)
end

Etantdonnéque("l'actionnaire a acheté {int} parts confirmées") do |quantity|
  create(:share_purchase, :confirmed, shareholder: @shareholder, quantity: quantity)
end

Etantdonné("que l'actionnaire a acheté {int} parts en attente") do |quantity|
  create(:share_purchase, shareholder: @shareholder, quantity: quantity, status: :pending)
end

Etantdonnéque("l'actionnaire a acheté {int} parts en attente") do |quantity|
  create(:share_purchase, shareholder: @shareholder, quantity: quantity, status: :pending)
end

Alors("le nom affiché de l'actionnaire doit être {string}") do |expected_name|
  expect(@shareholder.display_name).to eq(expected_name)
end

Alors("le nom affiché de l'actionnaire entreprise doit être {string}") do |expected_name|
  expect(@company_shareholder.display_name).to eq(expected_name)
end

Alors("le total des parts confirmées doit être {int}") do |expected_total|
  expect(@shareholder.total_confirmed_shares).to eq(expected_total)
end

Quand("l'actionnaire est supprimé") do
  @purchase_count = @shareholder.share_purchases.count
  @shareholder.destroy
end

Alors("les achats de parts doivent être supprimés") do
  expect(@purchase_count).to be > 0
  expect(SharePurchase.count).to eq(0)
end
