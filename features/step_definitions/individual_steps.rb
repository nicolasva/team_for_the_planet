# frozen_string_literal: true

Given("an individual with first name {string} and last name {string}") do |first_name, last_name|
  @individual = build(:individual, first_name: first_name, last_name: last_name)
end

Given("an individual without first name") do
  @individual = build(:individual, first_name: nil)
end

Given("an individual without last name") do
  @individual = build(:individual, last_name: nil)
end

Given("a registered individual {string} {string}") do |first_name, last_name|
  @individual = create(:individual, first_name: first_name, last_name: last_name)
end

Then("the individual should be valid") do
  expect(@individual).to be_valid
end

Then("the individual should not be valid") do
  expect(@individual).not_to be_valid
end

Then("the full name should be {string}") do |expected_name|
  expect(@individual.full_name).to eq(expected_name)
end

When("this individual becomes a shareholder") do
  @shareholder = create(:shareholder, ownerable: @individual)
end

Then("a shareholder should be created for this individual") do
  expect(@individual.shareholder).to eq(@shareholder)
  expect(@shareholder.ownerable).to eq(@individual)
end
