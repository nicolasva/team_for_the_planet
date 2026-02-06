# frozen_string_literal: true

Given("no existing badge data in the database") do
  ShareholderBadge.delete_all
  SharePurchase.delete_all
  Shareholder.delete_all
  Individual.delete_all
  Company.delete_all
end

Given("a shareholder with {int} confirmed share(s)") do |quantity|
  @shareholder = create(:shareholder)
  create(:share_purchase, :confirmed, shareholder: @shareholder, quantity: quantity)
end

Given("a shareholder with {int} pending shares") do |quantity|
  @shareholder = create(:shareholder)
  create(:share_purchase, shareholder: @shareholder, quantity: quantity, status: :pending)
end

Given("the shareholder already has the {string} badge") do |badge_key|
  create(:shareholder_badge, shareholder: @shareholder, badge_key: badge_key, category: "financial")
end

Given("a shareholder with a confirmed purchase in year {int}") do |year|
  @shareholder = create(:shareholder)
  create(:share_purchase, :confirmed, shareholder: @shareholder, purchased_at: Date.new(year, 6, 15))
end

Given("a shareholder with confirmed purchases in years {int} and {int}") do |year1, year2|
  @shareholder = create(:shareholder)
  create(:share_purchase, :confirmed, shareholder: @shareholder, purchased_at: Date.new(year1, 3, 10))
  create(:share_purchase, :confirmed, shareholder: @shareholder, purchased_at: Date.new(year2, 8, 20))
end

Given("{int} shareholders with the following confirmed shares:") do |count, table|
  @shareholders = []
  table.hashes.each do |row|
    shareholder = create(:shareholder)
    create(:share_purchase, :confirmed, shareholder: shareholder, quantity: row["shares"].to_i)
    @shareholders << shareholder
  end
end

Given("the shareholder has badges {string} and {string}") do |badge1, badge2|
  create(:shareholder_badge, shareholder: @shareholder, badge_key: badge1, category: "financial")
  create(:shareholder_badge, shareholder: @shareholder, badge_key: badge2, category: "financial")
end

When("I assign financial badges to the shareholder") do
  @service = BadgeService.new(@shareholder)
  @awarded_badges = @service.assign_financial_badges
end

When("I assign vintage badge to the shareholder") do
  @service = BadgeService.new(@shareholder)
  @vintage_badge = @service.assign_vintage_badge
end

When("the shareholder buys {int} more confirmed shares") do |quantity|
  create(:share_purchase, :confirmed, shareholder: @shareholder, quantity: quantity)
end

When("I bulk assign financial badges to all shareholders") do
  @total_assigned = BadgeService.bulk_assign_financial_badges
end

When("I request badge statistics for the shareholder") do
  @service = BadgeService.new(@shareholder)
  @statistics = @service.statistics
end

Then("the shareholder should have the {string} badge") do |badge_key|
  expect(@shareholder.has_badge?(:financial, badge_key)).to be true
end

Then("the shareholder should not have the {string} badge") do |badge_key|
  expect(@shareholder.has_badge?(:financial, badge_key)).to be false
end

Then("the shareholder should have {int} financial badge(s)") do |count|
  expect(@shareholder.financial_badges.count).to eq(count)
end

Then("the shareholder should have exactly {int} financial badges") do |count|
  expect(@shareholder.financial_badges.count).to eq(count)
end

Then("the shareholder should have the vintage badge {string}") do |year|
  expect(@shareholder.has_badge?(:vintage, year)).to be true
end

Then("the shareholder should not have the vintage badge {string}") do |year|
  expect(@shareholder.has_badge?(:vintage, year)).to be false
end

Then("a total of {int} badges should be assigned") do |count|
  expect(@total_assigned).to eq(count)
end

Then("the statistics should show {int} total badges") do |count|
  expect(@statistics[:total_badges]).to eq(count)
end

Then("the statistics should show {string} as missing") do |badge_key|
  expect(@statistics[:missing_financial]).to include(badge_key.to_sym)
end
