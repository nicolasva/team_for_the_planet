# frozen_string_literal: true

FactoryBot.define do
  factory :share_purchase do
    shareholder
    quantity { Faker::Number.between(from: 1, to: 100) }
    purchased_at { Faker::Date.between(from: 3.years.ago, to: Date.current) }
    status { :pending }

    # Trait pour un achat confirmé
    trait :confirmed do
      status { :confirmed }
    end

    # Trait pour un achat d'une année spécifique (badges millésimes)
    trait :in_year do
      transient do
        year { Date.current.year }
      end

      purchased_at { Faker::Date.in_date_period(year: year) }
    end
  end
end
