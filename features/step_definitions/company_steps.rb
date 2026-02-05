# frozen_string_literal: true

Given("a company with name {string}") do |name|
  @company = build(:company, name: name)
end

Given("a company without name") do
  @company = build(:company, name: nil)
end

Given("a registered company {string}") do |name|
  @company = create(:company, name: name)
end

Then("the company should be valid") do
  expect(@company).to be_valid
end

Then("the company should not be valid") do
  expect(@company).not_to be_valid
end

When("this company becomes a shareholder") do
  @shareholder = create(:shareholder, ownerable: @company)
end

Then("a shareholder should be created for this company") do
  expect(@company.shareholder).to eq(@shareholder)
  expect(@shareholder.ownerable).to eq(@company)
end
