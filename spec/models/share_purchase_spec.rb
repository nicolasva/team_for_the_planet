# frozen_string_literal: true

require "rails_helper"

RSpec.describe SharePurchase, type: :model do
  describe "validations" do
    it "is valid with valid attributes" do
      purchase = build(:share_purchase)
      expect(purchase).to be_valid
    end

    it "is invalid without a quantity" do
      purchase = build(:share_purchase, quantity: nil)
      expect(purchase).not_to be_valid
      expect(purchase.errors[:quantity]).to include("can't be blank")
    end

    it "is invalid with a quantity of 0" do
      purchase = build(:share_purchase, quantity: 0)
      expect(purchase).not_to be_valid
      expect(purchase.errors[:quantity]).to include("must be greater than 0")
    end

    it "is invalid with a negative quantity" do
      purchase = build(:share_purchase, quantity: -5)
      expect(purchase).not_to be_valid
      expect(purchase.errors[:quantity]).to include("must be greater than 0")
    end

    it "is invalid with a non-integer quantity" do
      purchase = build(:share_purchase, quantity: 10.5)
      expect(purchase).not_to be_valid
      expect(purchase.errors[:quantity]).to include("must be an integer")
    end

    it "is invalid without a purchased_at date" do
      purchase = build(:share_purchase, purchased_at: nil)
      expect(purchase).not_to be_valid
      expect(purchase.errors[:purchased_at]).to include("can't be blank")
    end

    it "is invalid without a shareholder" do
      purchase = build(:share_purchase, shareholder: nil)
      expect(purchase).not_to be_valid
    end
  end

  describe "associations" do
    it "belongs to a shareholder" do
      shareholder = create(:shareholder)
      purchase = create(:share_purchase, shareholder: shareholder)

      expect(purchase.shareholder).to eq(shareholder)
    end
  end

  describe "enum status" do
    it "defaults to pending" do
      purchase = create(:share_purchase)
      expect(purchase).to be_pending
    end

    it "can be set to confirmed" do
      purchase = create(:share_purchase, status: :confirmed)
      expect(purchase).to be_confirmed
    end

    it "provides scopes for each status" do
      shareholder = create(:shareholder)
      pending_purchase = create(:share_purchase, shareholder: shareholder, status: :pending)
      confirmed_purchase = create(:share_purchase, shareholder: shareholder, status: :confirmed)

      expect(SharePurchase.pending).to contain_exactly(pending_purchase)
      expect(SharePurchase.confirmed).to contain_exactly(confirmed_purchase)
    end
  end

  describe ".for_year scope" do
    it "returns purchases for a specific year" do
      shareholder = create(:shareholder)
      purchase_2024 = create(:share_purchase, shareholder: shareholder, purchased_at: Date.new(2024, 6, 15))
      purchase_2025 = create(:share_purchase, shareholder: shareholder, purchased_at: Date.new(2025, 3, 10))
      create(:share_purchase, shareholder: shareholder, purchased_at: Date.new(2023, 12, 1))

      expect(SharePurchase.for_year(2024)).to contain_exactly(purchase_2024)
      expect(SharePurchase.for_year(2025)).to contain_exactly(purchase_2025)
    end

    it "returns empty when no purchases for the year" do
      shareholder = create(:shareholder)
      create(:share_purchase, shareholder: shareholder, purchased_at: Date.new(2024, 6, 15))

      expect(SharePurchase.for_year(2020)).to be_empty
    end
  end

  describe "factory traits" do
    it "creates a confirmed purchase with :confirmed trait" do
      purchase = create(:share_purchase, :confirmed)
      expect(purchase).to be_confirmed
    end

    it "creates a purchase for a specific year with :in_year trait" do
      purchase = create(:share_purchase, :in_year, year: 2022)
      expect(purchase.purchased_at.year).to eq(2022)
    end
  end
end
