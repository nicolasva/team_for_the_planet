# frozen_string_literal: true

Given("an existing shareholder") do
  @shareholder = create(:shareholder)
end

Given("a pending purchase of {int} shares") do |quantity|
  @purchase = create(:share_purchase, shareholder: @shareholder, quantity: quantity, status: :pending)
end

Given("a purchase made in {int}") do |year|
  instance_variable_set("@purchase_#{year}",
    create(:share_purchase, shareholder: @shareholder, purchased_at: Date.new(year, 6, 15)))
end

When("a purchase of {int} shares is made on {string}") do |quantity, date|
  @purchase = build(:share_purchase, shareholder: @shareholder, quantity: quantity, purchased_at: Date.parse(date))
end

When("a purchase without quantity is made") do
  @purchase = build(:share_purchase, shareholder: @shareholder, quantity: nil)
end

When("a purchase of {int} shares is made") do |quantity|
  @purchase = build(:share_purchase, shareholder: @shareholder, quantity: quantity)
end

When("a purchase of {int} shares is made without date") do |quantity|
  @purchase = build(:share_purchase, shareholder: @shareholder, quantity: quantity, purchased_at: nil)
end

When("the purchase is confirmed") do
  @purchase.confirmed!
end

When("I filter purchases for year {int}") do |year|
  @filtered_purchases = SharePurchase.for_year(year)
end

Then("the purchase should be valid") do
  expect(@purchase).to be_valid
end

Then("the purchase should not be valid") do
  expect(@purchase).not_to be_valid
end

Then("the purchase should be pending by default") do
  @purchase.save!
  expect(@purchase).to be_pending
end

Then("the purchase should have confirmed status") do
  expect(@purchase).to be_confirmed
end

Then("I should get only the {int} purchase") do |year|
  expected_purchase = instance_variable_get("@purchase_#{year}")
  expect(@filtered_purchases).to contain_exactly(expected_purchase)
end
