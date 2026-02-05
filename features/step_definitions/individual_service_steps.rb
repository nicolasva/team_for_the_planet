# frozen_string_literal: true

# Steps for IndividualService

When("I create an individual {string} {string} via the service") do |first_name, last_name|
  service = IndividualService.new
  @individual = service.create({ first_name: first_name, last_name: last_name })
end

When("I create an individual {string} {string} as shareholder via the service") do |first_name, last_name|
  service = IndividualService.new
  @individual = service.create({ first_name: first_name, last_name: last_name }, as_shareholder: true)
end

Given("an existing individual {string} {string}") do |first_name, last_name|
  @individual = create(:individual, first_name: first_name, last_name: last_name)
end

Given("{int} existing individuals") do |count|
  @individuals = create_list(:individual, count)
end

When("I update the first name to {string} via the service") do |first_name|
  service = IndividualService.new(@individual)
  service.update(first_name: first_name)
end

When("I delete the individual via the service") do
  @individual_id = @individual.id
  IndividualService.new(@individual).destroy
end

When("I list all individuals via the service") do
  @result = IndividualService.all
end

Then("the individual should be saved") do
  expect(@individual).to be_persisted
end

Then("the individual should have first name {string}") do |first_name|
  expect(@individual.reload.first_name).to eq(first_name)
end

Then("the individual should have last name {string}") do |last_name|
  expect(@individual.last_name).to eq(last_name)
end

Then("the individual should be a shareholder") do
  expect(@individual.shareholder).to be_present
end

Then("the individual should no longer exist") do
  expect { Individual.find(@individual_id) }.to raise_error(ActiveRecord::RecordNotFound)
end

Then("I should get {int} individuals") do |count|
  expect(@result.count).to eq(count)
end
