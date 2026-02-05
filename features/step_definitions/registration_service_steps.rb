# frozen_string_literal: true

Given("no existing data in the database") do
  SharePurchase.delete_all
  Shareholder.delete_all
  Individual.delete_all
  Company.delete_all
  @registration_params = {}
end

Given("I have registration data with the following individuals:") do |table|
  @registration_params ||= {}
  @registration_params[:individuals] ||= []

  table.hashes.each do |row|
    individual_data = {
      first_name: row["first_name"].presence,
      last_name: row["last_name"].presence
    }

    if row["purchases_quantity"].present?
      individual_data[:share_purchases] = [
        {
          quantity: row["purchases_quantity"].to_i,
          purchased_at: row["purchases_date"],
          status: row["purchases_status"]&.to_sym
        }.compact
      ]
    end

    @registration_params[:individuals] << individual_data
  end
end

Given("I have registration data with the following companies:") do |table|
  @registration_params ||= {}
  @registration_params[:companies] ||= []

  table.hashes.each do |row|
    company_data = {
      name: row["name"].presence
    }

    if row["purchases_quantity"].present?
      company_data[:share_purchases] = [
        {
          quantity: row["purchases_quantity"].to_i,
          purchased_at: row["purchases_date"],
          status: row["purchases_status"]&.to_sym
        }.compact
      ]
    end

    @registration_params[:companies] << company_data
  end
end

Given("I have empty registration data") do
  @registration_params = {}
end

When("I call the registration service") do
  @result = RegistrationService.call(@registration_params)
end

Then("the registration should be successful") do
  expect(@result).to be_success
end

Then("the registration should fail") do
  expect(@result).to be_failure
end

Then("{int} individual(s) should be created") do |count|
  expect(Individual.count).to eq(count)
end

Then("{int} company/companies should be created") do |count|
  expect(Company.count).to eq(count)
end

Then("{int} shareholder(s) should be created") do |count|
  expect(Shareholder.count).to eq(count)
end

Then("{int} share purchase(s) should be created") do |count|
  expect(SharePurchase.count).to eq(count)
end

Then("the error should mention {string}") do |text|
  error_paths = @result.errors.map { |e| e[:path] }
  expect(error_paths.any? { |path| path.include?(text) }).to be true
end

Then("all share purchases should have pending status") do
  expect(@result.share_purchases.all?(&:pending?)).to be true
end
