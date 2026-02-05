# frozen_string_literal: true

require "rails_helper"

RSpec.describe Shareholder, type: :model do
  describe "associations" do
    it "belongs to an ownerable (Individual)" do
      individual = create(:individual)
      shareholder = create(:shareholder, ownerable: individual)

      expect(shareholder.ownerable).to eq(individual)
      expect(shareholder.ownerable_type).to eq("Individual")
    end

    it "belongs to an ownerable (Company)" do
      company = create(:company)
      shareholder = create(:shareholder, ownerable: company)

      expect(shareholder.ownerable).to eq(company)
      expect(shareholder.ownerable_type).to eq("Company")
    end

    it "has many share_purchases" do
      shareholder = create(:shareholder)
      purchase1 = create(:share_purchase, shareholder: shareholder)
      purchase2 = create(:share_purchase, shareholder: shareholder)

      expect(shareholder.share_purchases).to contain_exactly(purchase1, purchase2)
    end

    it "destroys associated share_purchases when destroyed" do
      shareholder = create(:shareholder)
      create(:share_purchase, shareholder: shareholder)
      create(:share_purchase, shareholder: shareholder)

      expect { shareholder.destroy }.to change(SharePurchase, :count).by(-2)
    end
  end

  describe "#display_name" do
    context "when ownerable is an Individual" do
      it "returns the individual's full name" do
        individual = create(:individual, first_name: "Marie", last_name: "Martin")
        shareholder = create(:shareholder, ownerable: individual)

        expect(shareholder.display_name).to eq("Marie Martin")
      end
    end

    context "when ownerable is a Company" do
      it "returns the company's name" do
        company = create(:company, name: "Acme Corp")
        shareholder = create(:shareholder, ownerable: company)

        expect(shareholder.display_name).to eq("Acme Corp")
      end
    end
  end

  describe "#total_confirmed_shares" do
    it "returns 0 when no purchases" do
      shareholder = create(:shareholder)
      expect(shareholder.total_confirmed_shares).to eq(0)
    end

    it "returns 0 when only pending purchases" do
      shareholder = create(:shareholder)
      create(:share_purchase, shareholder: shareholder, quantity: 10, status: :pending)
      create(:share_purchase, shareholder: shareholder, quantity: 20, status: :pending)

      expect(shareholder.total_confirmed_shares).to eq(0)
    end

    it "sums only confirmed purchases" do
      shareholder = create(:shareholder)
      create(:share_purchase, shareholder: shareholder, quantity: 10, status: :confirmed)
      create(:share_purchase, shareholder: shareholder, quantity: 20, status: :confirmed)
      create(:share_purchase, shareholder: shareholder, quantity: 50, status: :pending)

      expect(shareholder.total_confirmed_shares).to eq(30)
    end
  end

  describe "factory traits" do
    it "creates a shareholder with confirmed purchases using trait" do
      shareholder = create(:shareholder, :with_confirmed_purchases, purchases_count: 2, shares_per_purchase: 15)

      expect(shareholder.share_purchases.count).to eq(2)
      expect(shareholder.share_purchases.all?(&:confirmed?)).to be true
      expect(shareholder.total_confirmed_shares).to eq(30)
    end

    it "creates a company shareholder using trait" do
      shareholder = create(:shareholder, :company)

      expect(shareholder.ownerable).to be_a(Company)
    end
  end
end
