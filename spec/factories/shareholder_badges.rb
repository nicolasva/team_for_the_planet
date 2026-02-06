# frozen_string_literal: true

FactoryBot.define do
  factory :shareholder_badge do
    shareholder
    badge_key { "fourmi" }
    category { "financial" }
    awarded_at { Time.current }

    trait :fourmi do
      badge_key { "fourmi" }
      category { "financial" }
    end

    trait :luciole do
      badge_key { "luciole" }
      category { "financial" }
    end

    trait :abeille do
      badge_key { "abeille" }
      category { "financial" }
    end

    trait :vintage do
      category { "vintage" }
      badge_key { Faker::Number.between(from: 2018, to: 2025).to_s }
    end

    trait :vintage_2023 do
      category { "vintage" }
      badge_key { "2023" }
    end

    trait :vintage_2024 do
      category { "vintage" }
      badge_key { "2024" }
    end
  end
end
