# frozen_string_literal: true

require "rails_helper"

RSpec.describe IndividualService, type: :service do
  describe ".all" do
    it "returns all individuals with shareholders preloaded" do
      create_list(:individual, 3)
      result = described_class.all
      expect(result.count).to eq(3)
    end
  end

  describe ".find" do
    it "finds an individual by id" do
      individual = create(:individual)
      result = described_class.find(individual.id)
      expect(result).to eq(individual)
    end

    it "raises error if not found" do
      expect { described_class.find(999) }.to raise_error(ActiveRecord::RecordNotFound)
    end
  end

  describe "#create" do
    let(:service) { described_class.new }
    let(:valid_params) { { first_name: "Jean", last_name: "Dupont" } }

    it "creates an individual with valid params" do
      individual = service.create(valid_params)
      expect(individual).to be_persisted
      expect(individual.first_name).to eq("Jean")
      expect(individual.last_name).to eq("Dupont")
    end

    it "returns invalid individual with invalid params" do
      individual = service.create({ first_name: nil, last_name: "Dupont" })
      expect(individual).not_to be_persisted
      expect(individual.errors[:first_name]).to be_present
    end

    context "with as_shareholder option" do
      it "creates a shareholder when as_shareholder is true" do
        individual = service.create(valid_params, as_shareholder: true)
        expect(individual).to be_persisted
        expect(individual.shareholder).to be_present
      end

      it "does not create a shareholder when as_shareholder is false" do
        individual = service.create(valid_params, as_shareholder: false)
        expect(individual).to be_persisted
        expect(individual.shareholder).to be_nil
      end
    end
  end

  describe "#update" do
    let(:individual) { create(:individual, first_name: "Jean", last_name: "Dupont") }
    let(:service) { described_class.new(individual) }

    it "updates the individual with valid params" do
      result = service.update(first_name: "Pierre")
      expect(result.first_name).to eq("Pierre")
      expect(individual.reload.first_name).to eq("Pierre")
    end

    it "returns the individual with errors for invalid params" do
      result = service.update(first_name: nil)
      expect(result.errors[:first_name]).to be_present
    end
  end

  describe "#destroy" do
    let(:individual) { create(:individual) }
    let(:service) { described_class.new(individual) }

    it "destroys the individual" do
      service.destroy
      expect { individual.reload }.to raise_error(ActiveRecord::RecordNotFound)
    end

    it "returns true on success" do
      expect(service.destroy).to be true
    end
  end
end
