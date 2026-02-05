# frozen_string_literal: true

# Common steps for multiple features

Then("there should be an error on field {string}") do |field|
  entity = @individual || @company || @purchase
  expect(entity.errors[field]).not_to be_empty
end
