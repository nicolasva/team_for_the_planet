# frozen_string_literal: true

Etantdonné("une entreprise avec le nom {string}") do |name|
  @company = build(:company, name: name)
end

Etantdonné("une entreprise sans nom") do
  @company = build(:company, name: nil)
end

Etantdonné("une entreprise {string} enregistrée") do |name|
  @company = create(:company, name: name)
end

Alors("l'entreprise doit être valide") do
  expect(@company).to be_valid
end

Alors("l'entreprise ne doit pas être valide") do
  expect(@company).not_to be_valid
end

Quand("cette entreprise devient actionnaire") do
  @shareholder = create(:shareholder, ownerable: @company)
end

Alors("un actionnaire doit être créé pour cette entreprise") do
  expect(@company.shareholder).to eq(@shareholder)
  expect(@shareholder.ownerable).to eq(@company)
end
