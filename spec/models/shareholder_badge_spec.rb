# frozen_string_literal: true

require "rails_helper"

RSpec.describe ShareholderBadge, type: :model do
  describe "associations" do
    it "belongs to a shareholder" do
      badge = create(:shareholder_badge)
      expect(badge.shareholder).to be_present
    end
  end

  describe "validations" do
    it "is valid with valid attributes" do
      badge = build(:shareholder_badge)
      expect(badge).to be_valid
    end

    it "is invalid without a badge_key" do
      badge = build(:shareholder_badge, badge_key: nil)
      expect(badge).not_to be_valid
    end

    it "is invalid without a category" do
      badge = build(:shareholder_badge, category: nil)
      expect(badge).not_to be_valid
    end

    it "is invalid without awarded_at" do
      badge = build(:shareholder_badge, awarded_at: nil)
      expect(badge).not_to be_valid
    end

    it "is invalid with duplicate badge for same shareholder" do
      shareholder = create(:shareholder)
      create(:shareholder_badge, shareholder: shareholder, badge_key: "fourmi", category: "financial")
      duplicate = build(:shareholder_badge, shareholder: shareholder, badge_key: "fourmi", category: "financial")
      expect(duplicate).not_to be_valid
    end

    it "is invalid with unknown badge_key" do
      badge = build(:shareholder_badge, badge_key: "unknown_badge", category: "financial")
      expect(badge).not_to be_valid
    end

    it "is valid with vintage badge (year)" do
      badge = build(:shareholder_badge, :vintage_2024)
      expect(badge).to be_valid
    end
  end

  describe "scopes" do
    before do
      @shareholder = create(:shareholder)
      @financial_badge = create(:shareholder_badge, :fourmi, shareholder: @shareholder)
      @vintage_badge = create(:shareholder_badge, :vintage_2024, shareholder: @shareholder)
    end

    it "returns only financial badges" do
      expect(ShareholderBadge.financial).to include(@financial_badge)
      expect(ShareholderBadge.financial).not_to include(@vintage_badge)
    end

    it "returns only vintage badges" do
      expect(ShareholderBadge.vintage).to include(@vintage_badge)
      expect(ShareholderBadge.vintage).not_to include(@financial_badge)
    end
  end

  describe "#description" do
    it "returns description for financial badge" do
      badge = build(:shareholder_badge, :fourmi)
      expect(badge.description).to eq("Badge Fourmi - 1 action minimum")
    end

    it "returns description for vintage badge" do
      badge = build(:shareholder_badge, :vintage_2024)
      expect(badge.description).to eq("Millésime 2024")
    end
  end

  describe "#threshold" do
    it "returns threshold for financial badge" do
      badge = build(:shareholder_badge, :abeille)
      expect(badge.threshold).to eq(50)
    end

    it "returns nil for vintage badge" do
      badge = build(:shareholder_badge, :vintage_2024)
      expect(badge.threshold).to be_nil
    end
  end

  describe "factory traits" do
    it "creates a fourmi badge" do
      badge = create(:shareholder_badge, :fourmi)
      expect(badge.badge_key).to eq("fourmi")
      expect(badge.category).to eq("financial")
    end

    it "creates a luciole badge" do
      badge = create(:shareholder_badge, :luciole)
      expect(badge.badge_key).to eq("luciole")
    end

    it "creates an abeille badge" do
      badge = create(:shareholder_badge, :abeille)
      expect(badge.badge_key).to eq("abeille")
    end

    it "creates a vintage badge" do
      badge = create(:shareholder_badge, :vintage)
      expect(badge.category).to eq("vintage")
    end
  end
end
