# frozen_string_literal: true

# Steps for CompanyService

When("I create a company {string} via the service") do |name|
  service = CompanyService.new
  @company = service.create({ name: name })
end

When("I create a company {string} as shareholder via the service") do |name|
  service = CompanyService.new
  @company = service.create({ name: name }, as_shareholder: true)
end

Given("an existing company {string}") do |name|
  @company = create(:company, name: name)
end

Given("{int} existing companies") do |count|
  @companies = create_list(:company, count)
end

When("I update the name to {string} via the service") do |name|
  service = CompanyService.new(@company)
  service.update(name: name)
end

When("I delete the company via the service") do
  @company_id = @company.id
  CompanyService.new(@company).destroy
end

When("I list all companies via the service") do
  @result = CompanyService.all
end

Then("the company should be saved") do
  expect(@company).to be_persisted
end

Then("the company should have name {string}") do |name|
  expect(@company.reload.name).to eq(name)
end

Then("the company should be a shareholder") do
  expect(@company.shareholder).to be_present
end

Then("the company should no longer exist") do
  expect { Company.find(@company_id) }.to raise_error(ActiveRecord::RecordNotFound)
end

Then("I should get {int} companies") do |count|
  expect(@result.count).to eq(count)
end
