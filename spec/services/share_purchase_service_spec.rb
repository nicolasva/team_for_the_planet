# frozen_string_literal: true

require "rails_helper"

RSpec.describe SharePurchaseService, type: :service do
  describe ".find" do
    it "finds a share purchase by id" do
      purchase = create(:share_purchase)
      result = described_class.find(purchase.id)
      expect(result).to eq(purchase)
    end

    it "raises error if not found" do
      expect { described_class.find(999) }.to raise_error(ActiveRecord::RecordNotFound)
    end
  end

  describe ".for_year" do
    let(:shareholder) { create(:shareholder) }

    before do
      create(:share_purchase, shareholder: shareholder, purchased_at: Date.new(2023, 6, 15))
      create(:share_purchase, shareholder: shareholder, purchased_at: Date.new(2024, 3, 10))
      create(:share_purchase, shareholder: shareholder, purchased_at: Date.new(2024, 9, 20))
    end

    it "returns purchases for a specific year" do
      result = described_class.for_year(2024)
      expect(result.count).to eq(2)
    end
  end

  describe ".confirmed_for_year" do
    let(:shareholder) { create(:shareholder) }

    before do
      create(:share_purchase, :confirmed, shareholder: shareholder, purchased_at: Date.new(2024, 3, 10))
      create(:share_purchase, shareholder: shareholder, purchased_at: Date.new(2024, 9, 20), status: :pending)
    end

    it "returns only confirmed purchases for a specific year" do
      result = described_class.confirmed_for_year(2024)
      expect(result.count).to eq(1)
    end
  end

  describe ".confirm_batch" do
    let(:shareholder) { create(:shareholder) }

    it "confirms multiple purchases at once" do
      purchases = create_list(:share_purchase, 3, shareholder: shareholder, status: :pending)
      described_class.confirm_batch(SharePurchase.where(id: purchases.map(&:id)))

      purchases.each do |purchase|
        expect(purchase.reload).to be_confirmed
      end
    end
  end

  describe ".global_statistics" do
    before do
      shareholder = create(:shareholder)
      create(:share_purchase, :confirmed, shareholder: shareholder, quantity: 10)
      create(:share_purchase, :confirmed, shareholder: shareholder, quantity: 20)
      create(:share_purchase, shareholder: shareholder, quantity: 30, status: :pending)
    end

    it "returns correct global statistics" do
      stats = described_class.global_statistics
      expect(stats[:total_purchases]).to eq(3)
      expect(stats[:confirmed_purchases]).to eq(2)
      expect(stats[:pending_purchases]).to eq(1)
      expect(stats[:total_confirmed_shares]).to eq(30)
      expect(stats[:total_pending_shares]).to eq(30)
    end
  end

  describe "#create" do
    let(:shareholder) { create(:shareholder) }
    let(:service) { described_class.new }
    let(:valid_params) { { quantity: 10, purchased_at: Date.current, status: :pending } }

    it "creates a share purchase with valid params" do
      purchase = service.create(shareholder, valid_params)
      expect(purchase).to be_persisted
      expect(purchase.quantity).to eq(10)
      expect(purchase.shareholder).to eq(shareholder)
    end

    it "returns invalid purchase with invalid params" do
      purchase = service.create(shareholder, { quantity: nil, purchased_at: Date.current })
      expect(purchase).not_to be_persisted
      expect(purchase.errors[:quantity]).to be_present
    end
  end

  describe "#update" do
    let(:purchase) { create(:share_purchase, quantity: 10) }
    let(:service) { described_class.new(purchase) }

    it "updates the purchase with valid params" do
      result = service.update(quantity: 25)
      expect(result.quantity).to eq(25)
      expect(purchase.reload.quantity).to eq(25)
    end

    it "returns the purchase with errors for invalid params" do
      result = service.update(quantity: -5)
      expect(result.errors[:quantity]).to be_present
    end
  end

  describe "#destroy" do
    let(:purchase) { create(:share_purchase) }
    let(:service) { described_class.new(purchase) }

    it "destroys the purchase" do
      service.destroy
      expect { purchase.reload }.to raise_error(ActiveRecord::RecordNotFound)
    end

    it "returns true on success" do
      expect(service.destroy).to be true
    end
  end

  describe "#confirm" do
    let(:purchase) { create(:share_purchase, status: :pending) }
    let(:service) { described_class.new(purchase) }

    it "changes the status to confirmed" do
      service.confirm
      expect(purchase.reload).to be_confirmed
    end

    it "returns the confirmed purchase" do
      result = service.confirm
      expect(result).to be_confirmed
    end
  end
end
