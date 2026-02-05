# frozen_string_literal: true

require "rails_helper"

RSpec.describe CompanyService, type: :service do
  describe ".all" do
    it "returns all companies with shareholders preloaded" do
      create_list(:company, 3)
      result = described_class.all
      expect(result.count).to eq(3)
    end
  end

  describe ".find" do
    it "finds a company by id" do
      company = create(:company)
      result = described_class.find(company.id)
      expect(result).to eq(company)
    end

    it "raises error if not found" do
      expect { described_class.find(999) }.to raise_error(ActiveRecord::RecordNotFound)
    end
  end

  describe "#create" do
    let(:service) { described_class.new }
    let(:valid_params) { { name: "Acme Corp" } }

    it "creates a company with valid params" do
      company = service.create(valid_params)
      expect(company).to be_persisted
      expect(company.name).to eq("Acme Corp")
    end

    it "returns invalid company with invalid params" do
      company = service.create({ name: nil })
      expect(company).not_to be_persisted
      expect(company.errors[:name]).to be_present
    end

    context "with as_shareholder option" do
      it "creates a shareholder when as_shareholder is true" do
        company = service.create(valid_params, as_shareholder: true)
        expect(company).to be_persisted
        expect(company.shareholder).to be_present
      end

      it "does not create a shareholder when as_shareholder is false" do
        company = service.create(valid_params, as_shareholder: false)
        expect(company).to be_persisted
        expect(company.shareholder).to be_nil
      end
    end
  end

  describe "#update" do
    let(:company) { create(:company, name: "Old Name") }
    let(:service) { described_class.new(company) }

    it "updates the company with valid params" do
      result = service.update(name: "New Name")
      expect(result.name).to eq("New Name")
      expect(company.reload.name).to eq("New Name")
    end

    it "returns the company with errors for invalid params" do
      result = service.update(name: nil)
      expect(result.errors[:name]).to be_present
    end
  end

  describe "#destroy" do
    let(:company) { create(:company) }
    let(:service) { described_class.new(company) }

    it "destroys the company" do
      service.destroy
      expect { company.reload }.to raise_error(ActiveRecord::RecordNotFound)
    end

    it "returns true on success" do
      expect(service.destroy).to be true
    end
  end
end
