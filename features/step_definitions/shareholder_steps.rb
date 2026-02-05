# frozen_string_literal: true

Given("an individual shareholder {string} {string}") do |first_name, last_name|
  individual = create(:individual, first_name: first_name, last_name: last_name)
  @shareholder = create(:shareholder, ownerable: individual)
end

Given("a company shareholder {string}") do |name|
  company = create(:company, name: name)
  @company_shareholder = create(:shareholder, ownerable: company)
end

Given("the shareholder has purchased {int} confirmed shares") do |quantity|
  create(:share_purchase, :confirmed, shareholder: @shareholder, quantity: quantity)
end

Given("the shareholder has purchased {int} pending shares") do |quantity|
  create(:share_purchase, shareholder: @shareholder, quantity: quantity, status: :pending)
end

Then("the shareholder display name should be {string}") do |expected_name|
  expect(@shareholder.display_name).to eq(expected_name)
end

Then("the company shareholder display name should be {string}") do |expected_name|
  expect(@company_shareholder.display_name).to eq(expected_name)
end

Then("the total confirmed shares should be {int}") do |expected_total|
  expect(@shareholder.total_confirmed_shares).to eq(expected_total)
end

When("the shareholder is deleted") do
  @purchase_count = @shareholder.share_purchases.count
  @shareholder.destroy
end

Then("the share purchases should be deleted") do
  expect(@purchase_count).to be > 0
  expect(SharePurchase.count).to eq(0)
end
