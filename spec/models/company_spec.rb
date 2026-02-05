# frozen_string_literal: true

require "rails_helper"

RSpec.describe Company, type: :model do
  describe "validations" do
    it "is valid with valid attributes" do
      company = build(:company)
      expect(company).to be_valid
    end

    it "is invalid without a name" do
      company = build(:company, name: nil)
      expect(company).not_to be_valid
      expect(company.errors[:name]).to include("can't be blank")
    end
  end

  describe "associations" do
    it "can have one shareholder" do
      company = create(:company)
      shareholder = create(:shareholder, ownerable: company)

      expect(company.shareholder).to eq(shareholder)
    end

    it "destroys associated shareholder when destroyed" do
      company = create(:company)
      create(:shareholder, ownerable: company)

      expect { company.destroy }.to change(Shareholder, :count).by(-1)
    end
  end
end
