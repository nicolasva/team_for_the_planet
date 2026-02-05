# frozen_string_literal: true

require "rails_helper"

RSpec.describe Individual, type: :model do
  describe "validations" do
    it "is valid with valid attributes" do
      individual = build(:individual)
      expect(individual).to be_valid
    end

    it "is invalid without a first_name" do
      individual = build(:individual, first_name: nil)
      expect(individual).not_to be_valid
      expect(individual.errors[:first_name]).to include("can't be blank")
    end

    it "is invalid without a last_name" do
      individual = build(:individual, last_name: nil)
      expect(individual).not_to be_valid
      expect(individual.errors[:last_name]).to include("can't be blank")
    end
  end

  describe "associations" do
    it "can have one shareholder" do
      individual = create(:individual)
      shareholder = create(:shareholder, ownerable: individual)

      expect(individual.shareholder).to eq(shareholder)
    end

    it "destroys associated shareholder when destroyed" do
      individual = create(:individual)
      create(:shareholder, ownerable: individual)

      expect { individual.destroy }.to change(Shareholder, :count).by(-1)
    end
  end

  describe "#full_name" do
    it "returns the concatenation of first_name and last_name" do
      individual = build(:individual, first_name: "Jean", last_name: "Dupont")
      expect(individual.full_name).to eq("Jean Dupont")
    end
  end
end
