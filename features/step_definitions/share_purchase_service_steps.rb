# frozen_string_literal: true

# Steps for SharePurchaseService

Given("an existing shareholder for purchases") do
  @shareholder = create(:shareholder)
end

Given("a pending share purchase") do
  @shareholder = create(:shareholder)
  @purchase = create(:share_purchase, shareholder: @shareholder, status: :pending)
end

Given("{int} pending share purchases") do |count|
  @shareholder = create(:shareholder)
  @purchases = create_list(:share_purchase, count, shareholder: @shareholder, status: :pending)
end

Given("purchases in {int} and {int}") do |year1, year2|
  @shareholder = create(:shareholder)
  @purchase_year1 = create(:share_purchase, shareholder: @shareholder, purchased_at: Date.new(year1, 6, 15))
  @purchase_year2 = create(:share_purchase, shareholder: @shareholder, purchased_at: Date.new(year2, 6, 15))
  @year2 = year2
end

Given("multiple confirmed and pending purchases") do
  @shareholder = create(:shareholder)
  create(:share_purchase, :confirmed, shareholder: @shareholder, quantity: 10)
  create(:share_purchase, :confirmed, shareholder: @shareholder, quantity: 20)
  create(:share_purchase, shareholder: @shareholder, quantity: 30, status: :pending)
end

When("I create a purchase of {int} shares via the service") do |quantity|
  service = SharePurchaseService.new
  @purchase = service.create(@shareholder, { quantity: quantity, purchased_at: Date.current })
end

When("I confirm the purchase via the service") do
  SharePurchaseService.new(@purchase).confirm
end

When("I confirm all purchases in batch via the service") do
  SharePurchaseService.confirm_batch(SharePurchase.where(id: @purchases.map(&:id)))
end

When("I filter purchases for year {int} via the service") do |year|
  @result = SharePurchaseService.for_year(year)
end

When("I request global statistics via the service") do
  @statistics = SharePurchaseService.global_statistics
end

Then("the purchase should be saved") do
  expect(@purchase).to be_persisted
end

Then("the purchase should have quantity of {int}") do |quantity|
  expect(@purchase.quantity).to eq(quantity)
end

Then("the purchase should be confirmed") do
  expect(@purchase.reload).to be_confirmed
end

Then("all purchases should be confirmed") do
  @purchases.each do |purchase|
    expect(purchase.reload).to be_confirmed
  end
end

Then("I should get only the {int} purchases") do |year|
  expect(@result.count).to eq(1)
  expect(@result.first.purchased_at.year).to eq(year)
end

Then("I should get the confirmed purchases count") do
  expect(@statistics[:confirmed_purchases]).to eq(2)
end

Then("I should get the total confirmed shares") do
  expect(@statistics[:total_confirmed_shares]).to eq(30)
end
