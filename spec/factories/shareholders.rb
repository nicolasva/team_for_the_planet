# frozen_string_literal: true

FactoryBot.define do
  factory :shareholder do
    # Par défaut, crée un actionnaire individu
    association :ownerable, factory: :individual

    # Trait pour créer un actionnaire entreprise
    trait :company do
      association :ownerable, factory: :company
    end

    # Trait pour créer un actionnaire avec des achats confirmés
    trait :with_confirmed_purchases do
      transient do
        purchases_count { 3 }
        shares_per_purchase { 10 }
      end

      after(:create) do |shareholder, evaluator|
        create_list(:share_purchase, evaluator.purchases_count,
                    shareholder: shareholder,
                    quantity: evaluator.shares_per_purchase,
                    status: :confirmed)
      end
    end
  end
end
