# frozen_string_literal: true

require "rails_helper"

RSpec.describe ShareholderService, type: :service do
  describe ".all" do
    it "returns all shareholders with associations preloaded" do
      create_list(:shareholder, 3)
      result = described_class.all
      expect(result.count).to eq(3)
    end
  end

  describe ".find" do
    it "finds a shareholder by id" do
      shareholder = create(:shareholder)
      result = described_class.find(shareholder.id)
      expect(result).to eq(shareholder)
    end

    it "raises error if not found" do
      expect { described_class.find(999) }.to raise_error(ActiveRecord::RecordNotFound)
    end
  end

  describe ".individuals_without_shareholder" do
    it "returns individuals who are not shareholders" do
      individual_with = create(:individual)
      create(:shareholder, ownerable: individual_with)
      individual_without = create(:individual)

      result = described_class.individuals_without_shareholder
      expect(result).to include(individual_without)
      expect(result).not_to include(individual_with)
    end
  end

  describe ".companies_without_shareholder" do
    it "returns companies who are not shareholders" do
      company_with = create(:company)
      create(:shareholder, ownerable: company_with)
      company_without = create(:company)

      result = described_class.companies_without_shareholder
      expect(result).to include(company_without)
      expect(result).not_to include(company_with)
    end
  end

  describe "#create" do
    let(:service) { described_class.new }

    context "with an individual" do
      let(:individual) { create(:individual) }

      it "creates a shareholder for the individual" do
        shareholder = service.create(individual)
        expect(shareholder).to be_persisted
        expect(shareholder.ownerable).to eq(individual)
      end
    end

    context "with a company" do
      let(:company) { create(:company) }

      it "creates a shareholder for the company" do
        shareholder = service.create(company)
        expect(shareholder).to be_persisted
        expect(shareholder.ownerable).to eq(company)
      end
    end
  end

  describe "#create_from_individual" do
    let(:service) { described_class.new }
    let(:individual) { create(:individual) }

    it "creates a shareholder for the individual" do
      shareholder = service.create_from_individual(individual)
      expect(shareholder).to be_persisted
      expect(shareholder.ownerable_type).to eq("Individual")
    end
  end

  describe "#create_from_company" do
    let(:service) { described_class.new }
    let(:company) { create(:company) }

    it "creates a shareholder for the company" do
      shareholder = service.create_from_company(company)
      expect(shareholder).to be_persisted
      expect(shareholder.ownerable_type).to eq("Company")
    end
  end

  describe "#destroy" do
    let(:shareholder) { create(:shareholder) }
    let(:service) { described_class.new(shareholder) }

    it "destroys the shareholder" do
      service.destroy
      expect { shareholder.reload }.to raise_error(ActiveRecord::RecordNotFound)
    end

    it "returns true on success" do
      expect(service.destroy).to be true
    end

    it "destroys associated share purchases" do
      create(:share_purchase, shareholder: shareholder)
      expect { service.destroy }.to change(SharePurchase, :count).by(-1)
    end
  end

  describe "#statistics" do
    let(:shareholder) { create(:shareholder) }
    let(:service) { described_class.new(shareholder) }

    before do
      create(:share_purchase, :confirmed, shareholder: shareholder, quantity: 10, purchased_at: Date.new(2023, 1, 1))
      create(:share_purchase, :confirmed, shareholder: shareholder, quantity: 20, purchased_at: Date.new(2024, 6, 15))
      create(:share_purchase, shareholder: shareholder, quantity: 30, status: :pending, purchased_at: Date.new(2024, 3, 10))
    end

    it "returns correct statistics" do
      stats = service.statistics
      expect(stats[:total_purchases]).to eq(3)
      expect(stats[:confirmed_shares]).to eq(30)
      expect(stats[:pending_shares]).to eq(30)
      expect(stats[:first_purchase_date]).to eq(Date.new(2023, 1, 1))
      expect(stats[:last_purchase_date]).to eq(Date.new(2024, 6, 15))
    end
  end
end
