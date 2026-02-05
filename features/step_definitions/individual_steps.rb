# frozen_string_literal: true

Etantdonné("un individu avec le prénom {string} et le nom {string}") do |first_name, last_name|
  @individual = build(:individual, first_name: first_name, last_name: last_name)
end

Etantdonné("un individu sans prénom") do
  @individual = build(:individual, first_name: nil)
end

Etantdonné("un individu sans nom") do
  @individual = build(:individual, last_name: nil)
end

Etantdonné("un individu {string} {string} enregistré") do |first_name, last_name|
  @individual = create(:individual, first_name: first_name, last_name: last_name)
end

Alors("l'individu doit être valide") do
  expect(@individual).to be_valid
end

Alors("l'individu ne doit pas être valide") do
  expect(@individual).not_to be_valid
end

Alors("le nom complet doit être {string}") do |expected_name|
  expect(@individual.full_name).to eq(expected_name)
end

Quand("cet individu devient actionnaire") do
  @shareholder = create(:shareholder, ownerable: @individual)
end

Alors("un actionnaire doit être créé pour cet individu") do
  expect(@individual.shareholder).to eq(@shareholder)
  expect(@shareholder.ownerable).to eq(@individual)
end
