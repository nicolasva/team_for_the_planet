# frozen_string_literal: true

require "rails_helper"

RSpec.describe BadgeService, type: :service do
  describe "#assign_financial_badges" do
    context "with 1 confirmed share" do
      let(:shareholder) { create(:shareholder) }

      before do
        create(:share_purchase, :confirmed, shareholder: shareholder, quantity: 1)
      end

      it "assigns only fourmi badge" do
        service = described_class.new(shareholder)
        awarded = service.assign_financial_badges

        expect(awarded.size).to eq(1)
        expect(shareholder.has_badge?(:financial, :fourmi)).to be true
        expect(shareholder.has_badge?(:financial, :luciole)).to be false
      end
    end

    context "with 10 confirmed shares" do
      let(:shareholder) { create(:shareholder) }

      before do
        create(:share_purchase, :confirmed, shareholder: shareholder, quantity: 10)
      end

      it "assigns fourmi and luciole badges" do
        service = described_class.new(shareholder)
        awarded = service.assign_financial_badges

        expect(awarded.size).to eq(2)
        expect(shareholder.has_badge?(:financial, :fourmi)).to be true
        expect(shareholder.has_badge?(:financial, :luciole)).to be true
        expect(shareholder.has_badge?(:financial, :abeille)).to be false
      end
    end

    context "with 50 confirmed shares" do
      let(:shareholder) { create(:shareholder) }

      before do
        create(:share_purchase, :confirmed, shareholder: shareholder, quantity: 50)
      end

      it "assigns all three badges (cumulative)" do
        service = described_class.new(shareholder)
        awarded = service.assign_financial_badges

        expect(awarded.size).to eq(3)
        expect(shareholder.has_badge?(:financial, :fourmi)).to be true
        expect(shareholder.has_badge?(:financial, :luciole)).to be true
        expect(shareholder.has_badge?(:financial, :abeille)).to be true
      end
    end

    context "with 0 confirmed shares" do
      let(:shareholder) { create(:shareholder) }

      it "assigns no badges" do
        service = described_class.new(shareholder)
        awarded = service.assign_financial_badges

        expect(awarded).to be_empty
      end
    end

    context "with only pending shares" do
      let(:shareholder) { create(:shareholder) }

      before do
        create(:share_purchase, shareholder: shareholder, quantity: 100, status: :pending)
      end

      it "assigns no badges (pending shares don't count)" do
        service = described_class.new(shareholder)
        awarded = service.assign_financial_badges

        expect(awarded).to be_empty
      end
    end

    context "when badges already exist" do
      let(:shareholder) { create(:shareholder) }

      before do
        create(:share_purchase, :confirmed, shareholder: shareholder, quantity: 50)
        create(:shareholder_badge, :fourmi, shareholder: shareholder)
      end

      it "does not duplicate existing badges" do
        service = described_class.new(shareholder)
        awarded = service.assign_financial_badges

        expect(awarded.size).to eq(2) # luciole and abeille only
        expect(shareholder.shareholder_badges.where(badge_key: "fourmi").count).to eq(1)
      end
    end

    context "when shareholder buys more shares" do
      let(:shareholder) { create(:shareholder) }

      it "adds new badges when threshold is reached" do
        # Start with 10 shares
        create(:share_purchase, :confirmed, shareholder: shareholder, quantity: 10)
        service = described_class.new(shareholder)
        service.assign_financial_badges

        expect(shareholder.has_badge?(:financial, :abeille)).to be false

        # Buy 40 more shares (total 50)
        create(:share_purchase, :confirmed, shareholder: shareholder, quantity: 40)
        service.assign_financial_badges

        expect(shareholder.has_badge?(:financial, :abeille)).to be true
      end
    end
  end

  describe "#assign_vintage_badge" do
    let(:shareholder) { create(:shareholder) }

    context "with confirmed purchases" do
      before do
        create(:share_purchase, :confirmed, shareholder: shareholder, purchased_at: Date.new(2023, 5, 15))
      end

      it "assigns vintage badge based on first purchase year" do
        service = described_class.new(shareholder)
        badge = service.assign_vintage_badge

        expect(badge).to be_persisted
        expect(badge.badge_key).to eq("2023")
        expect(badge.category).to eq("vintage")
      end
    end

    context "with multiple purchases in different years" do
      before do
        create(:share_purchase, :confirmed, shareholder: shareholder, purchased_at: Date.new(2023, 5, 15))
        create(:share_purchase, :confirmed, shareholder: shareholder, purchased_at: Date.new(2024, 1, 10))
      end

      it "uses the earliest purchase year" do
        service = described_class.new(shareholder)
        badge = service.assign_vintage_badge

        expect(badge.badge_key).to eq("2023")
      end
    end

    context "without confirmed purchases" do
      before do
        create(:share_purchase, shareholder: shareholder, status: :pending)
      end

      it "returns nil" do
        service = described_class.new(shareholder)
        badge = service.assign_vintage_badge

        expect(badge).to be_nil
      end
    end

    context "when vintage badge already exists" do
      before do
        create(:share_purchase, :confirmed, shareholder: shareholder, purchased_at: Date.new(2023, 5, 15))
        create(:shareholder_badge, :vintage_2023, shareholder: shareholder)
      end

      it "does not duplicate badge" do
        service = described_class.new(shareholder)
        badge = service.assign_vintage_badge

        expect(badge).to be_nil
        expect(shareholder.vintage_badges.count).to eq(1)
      end
    end
  end

  describe "#assign_all_badges" do
    let(:shareholder) { create(:shareholder) }

    before do
      create(:share_purchase, :confirmed, shareholder: shareholder, quantity: 50, purchased_at: Date.new(2024, 3, 1))
    end

    it "assigns both financial and vintage badges" do
      service = described_class.new(shareholder)
      result = service.assign_all_badges

      expect(result[:financial].size).to eq(3)
      expect(result[:vintage]).to be_persisted
    end
  end

  describe "#missing_financial_badges" do
    let(:shareholder) { create(:shareholder) }

    before do
      create(:share_purchase, :confirmed, shareholder: shareholder, quantity: 50)
      create(:shareholder_badge, :fourmi, shareholder: shareholder)
    end

    it "returns badges not yet awarded" do
      service = described_class.new(shareholder)
      missing = service.missing_financial_badges

      expect(missing).to contain_exactly(:luciole, :abeille)
    end
  end

  describe ".assign_financial_badges_to_all" do
    before do
      shareholder1 = create(:shareholder)
      shareholder2 = create(:shareholder)
      create(:share_purchase, :confirmed, shareholder: shareholder1, quantity: 10)
      create(:share_purchase, :confirmed, shareholder: shareholder2, quantity: 50)
    end

    it "assigns badges to all shareholders" do
      count = described_class.assign_financial_badges_to_all

      expect(count).to eq(5) # 2 for shareholder1, 3 for shareholder2
    end
  end

  describe ".bulk_assign_financial_badges" do
    before do
      @shareholder1 = create(:shareholder)
      @shareholder2 = create(:shareholder)
      create(:share_purchase, :confirmed, shareholder: @shareholder1, quantity: 10)
      create(:share_purchase, :confirmed, shareholder: @shareholder2, quantity: 50)
    end

    it "bulk inserts badges efficiently" do
      count = described_class.bulk_assign_financial_badges

      expect(count).to eq(5)
      expect(@shareholder1.reload.shareholder_badges.count).to eq(2)
      expect(@shareholder2.reload.shareholder_badges.count).to eq(3)
    end

    it "can target specific shareholders" do
      count = described_class.bulk_assign_financial_badges([@shareholder1.id])

      expect(count).to eq(2)
      expect(@shareholder1.reload.shareholder_badges.count).to eq(2)
      expect(@shareholder2.reload.shareholder_badges.count).to eq(0)
    end
  end

  describe "#statistics" do
    let(:shareholder) { create(:shareholder) }

    before do
      create(:share_purchase, :confirmed, shareholder: shareholder, quantity: 50, purchased_at: Date.new(2024, 1, 1))
      create(:shareholder_badge, :fourmi, shareholder: shareholder)
      create(:shareholder_badge, :luciole, shareholder: shareholder)
      create(:shareholder_badge, :vintage_2024, shareholder: shareholder)
    end

    it "returns complete statistics" do
      service = described_class.new(shareholder)
      stats = service.statistics

      expect(stats[:total_badges]).to eq(3)
      expect(stats[:financial_badges]).to contain_exactly("fourmi", "luciole")
      expect(stats[:vintage_badges]).to contain_exactly("2024")
      expect(stats[:missing_financial]).to contain_exactly(:abeille)
    end
  end
end
