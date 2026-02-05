# frozen_string_literal: true

# Steps for ShareholderService

Given("an individual {string} {string} without shareholder status") do |first_name, last_name|
  @individual = create(:individual, first_name: first_name, last_name: last_name)
end

Given("a company {string} without shareholder status") do |name|
  @company = create(:company, name: name)
end

Given("a shareholder with purchases") do
  @shareholder = create(:shareholder)
  create(:share_purchase, :confirmed, shareholder: @shareholder, quantity: 10)
  create(:share_purchase, :confirmed, shareholder: @shareholder, quantity: 20)
  create(:share_purchase, shareholder: @shareholder, quantity: 30, status: :pending)
end

Given("{int} individuals of which {int} is a shareholder") do |total, shareholder_count|
  @individuals = create_list(:individual, total)
  @individuals.first(shareholder_count).each do |individual|
    create(:shareholder, ownerable: individual)
  end
end

Given("an existing shareholder with purchases") do
  @shareholder = create(:shareholder)
  @purchases = create_list(:share_purchase, 2, shareholder: @shareholder)
end

When("I create a shareholder for this individual via the service") do
  service = ShareholderService.new
  @shareholder = service.create(@individual)
end

When("I create a shareholder for this company via the service") do
  service = ShareholderService.new
  @shareholder = service.create(@company)
end

When("I request the statistics via the service") do
  service = ShareholderService.new(@shareholder)
  @statistics = service.statistics
end

When("I list individuals without shareholder status via the service") do
  @result = ShareholderService.individuals_without_shareholder
end

When("I delete the shareholder via the service") do
  @shareholder_id = @shareholder.id
  @purchase_ids = @shareholder.share_purchases.pluck(:id)
  ShareholderService.new(@shareholder).destroy
end

Then("a shareholder should be created") do
  expect(@shareholder).to be_persisted
end

Then("the shareholder should be linked to the individual") do
  expect(@shareholder.ownerable).to eq(@individual)
  expect(@shareholder.ownerable_type).to eq("Individual")
end

Then("the shareholder should be linked to the company") do
  expect(@shareholder.ownerable).to eq(@company)
  expect(@shareholder.ownerable_type).to eq("Company")
end

Then("I should get the total purchases count") do
  expect(@statistics[:total_purchases]).to eq(3)
end

Then("I should get the shareholder total confirmed shares") do
  expect(@statistics[:confirmed_shares]).to eq(30)
end

Then("I should get the total pending shares") do
  expect(@statistics[:pending_shares]).to eq(30)
end

Then("the shareholder should no longer exist") do
  expect { Shareholder.find(@shareholder_id) }.to raise_error(ActiveRecord::RecordNotFound)
end

Then("the associated purchases should be deleted") do
  @purchase_ids.each do |id|
    expect { SharePurchase.find(id) }.to raise_error(ActiveRecord::RecordNotFound)
  end
end
