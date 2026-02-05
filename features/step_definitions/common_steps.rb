# frozen_string_literal: true

# Steps communs à plusieurs features

Alors("il doit y avoir une erreur sur le champ {string}") do |field|
  entity = @individual || @company || @purchase
  expect(entity.errors[field]).not_to be_empty
end
