# frozen_string_literal: true

require "rails_helper"

RSpec.describe RegistrationService, type: :service do
  describe ".call" do
    context "with valid individuals only" do
      let(:params) do
        {
          individuals: [
            {
              first_name: "Jean",
              last_name: "Dupont",
              share_purchases: [
                { quantity: 10, purchased_at: "2024-01-15", status: :confirmed },
                { quantity: 20, purchased_at: "2024-06-01", status: :pending }
              ]
            },
            {
              first_name: "Marie",
              last_name: "Martin",
              share_purchases: [
                { quantity: 50, purchased_at: "2023-03-20", status: :confirmed }
              ]
            }
          ]
        }
      end

      it "creates all individuals" do
        result = described_class.call(params)
        expect(result.individuals.count).to eq(2)
        expect(result.individuals.first.first_name).to eq("Jean")
        expect(result.individuals.last.first_name).to eq("Marie")
      end

      it "creates shareholders for each individual" do
        result = described_class.call(params)
        expect(result.shareholders.count).to eq(2)
        expect(result.shareholders.all? { |s| s.ownerable_type == "Individual" }).to be true
      end

      it "creates share purchases" do
        result = described_class.call(params)
        expect(result.share_purchases.count).to eq(3)
      end

      it "returns success" do
        result = described_class.call(params)
        expect(result).to be_success
        expect(result.errors).to be_empty
      end
    end

    context "with valid companies only" do
      let(:params) do
        {
          companies: [
            {
              name: "Acme Corp",
              share_purchases: [
                { quantity: 100, purchased_at: "2024-02-10", status: :confirmed }
              ]
            },
            {
              name: "GreenTech SA",
              share_purchases: [
                { quantity: 200, purchased_at: "2024-05-15", status: :pending }
              ]
            }
          ]
        }
      end

      it "creates all companies" do
        result = described_class.call(params)
        expect(result.companies.count).to eq(2)
        expect(result.companies.first.name).to eq("Acme Corp")
      end

      it "creates shareholders for each company" do
        result = described_class.call(params)
        expect(result.shareholders.count).to eq(2)
        expect(result.shareholders.all? { |s| s.ownerable_type == "Company" }).to be true
      end

      it "creates share purchases" do
        result = described_class.call(params)
        expect(result.share_purchases.count).to eq(2)
      end

      it "returns success" do
        result = described_class.call(params)
        expect(result).to be_success
      end
    end

    context "with both individuals and companies" do
      let(:params) do
        {
          individuals: [
            {
              first_name: "Jean",
              last_name: "Dupont",
              share_purchases: [
                { quantity: 10, purchased_at: Date.new(2024, 1, 15), status: :confirmed }
              ]
            }
          ],
          companies: [
            {
              name: "Acme Corp",
              share_purchases: [
                { quantity: 100, purchased_at: Date.new(2024, 2, 10), status: :confirmed }
              ]
            }
          ]
        }
      end

      it "creates both individuals and companies" do
        result = described_class.call(params)
        expect(result.individuals.count).to eq(1)
        expect(result.companies.count).to eq(1)
      end

      it "creates shareholders for all" do
        result = described_class.call(params)
        expect(result.shareholders.count).to eq(2)
      end

      it "creates all share purchases" do
        result = described_class.call(params)
        expect(result.share_purchases.count).to eq(2)
      end
    end

    context "with shareholders without purchases" do
      let(:params) do
        {
          individuals: [
            { first_name: "Jean", last_name: "Dupont" }
          ],
          companies: [
            { name: "Acme Corp" }
          ]
        }
      end

      it "creates individuals and companies" do
        result = described_class.call(params)
        expect(result.individuals.count).to eq(1)
        expect(result.companies.count).to eq(1)
      end

      it "creates shareholders without purchases" do
        result = described_class.call(params)
        expect(result.shareholders.count).to eq(2)
        expect(result.share_purchases).to be_empty
      end

      it "returns success" do
        result = described_class.call(params)
        expect(result).to be_success
      end
    end

    context "with invalid individual data" do
      let(:params) do
        {
          individuals: [
            { first_name: "Jean", last_name: "Dupont" },
            { first_name: nil, last_name: "Martin" }
          ]
        }
      end

      it "returns failure" do
        result = described_class.call(params)
        expect(result).to be_failure
      end

      it "includes errors" do
        result = described_class.call(params)
        expect(result.errors).not_to be_empty
        expect(result.errors.first[:path]).to eq("individuals[1]")
      end

      it "rolls back all changes" do
        expect { described_class.call(params) }.not_to change(Individual, :count)
      end
    end

    context "with invalid company data" do
      let(:params) do
        {
          companies: [
            { name: "Acme Corp" },
            { name: nil }
          ]
        }
      end

      it "returns failure" do
        result = described_class.call(params)
        expect(result).to be_failure
      end

      it "rolls back all changes" do
        expect { described_class.call(params) }.not_to change(Company, :count)
      end
    end

    context "with invalid share purchase data" do
      let(:params) do
        {
          individuals: [
            {
              first_name: "Jean",
              last_name: "Dupont",
              share_purchases: [
                { quantity: -10, purchased_at: "2024-01-15" }
              ]
            }
          ]
        }
      end

      it "returns failure" do
        result = described_class.call(params)
        expect(result).to be_failure
      end

      it "includes purchase errors" do
        result = described_class.call(params)
        expect(result.errors.first[:path]).to include("share_purchases")
      end

      it "rolls back all changes" do
        expect { described_class.call(params) }.not_to change(Individual, :count)
        expect { described_class.call(params) }.not_to change(SharePurchase, :count)
      end
    end

    context "with empty params" do
      let(:params) { {} }

      it "returns success with empty results" do
        result = described_class.call(params)
        expect(result).to be_success
        expect(result.individuals).to be_empty
        expect(result.companies).to be_empty
        expect(result.shareholders).to be_empty
        expect(result.share_purchases).to be_empty
      end
    end

    context "with default status" do
      let(:params) do
        {
          individuals: [
            {
              first_name: "Jean",
              last_name: "Dupont",
              share_purchases: [
                { quantity: 10, purchased_at: "2024-01-15" }
              ]
            }
          ]
        }
      end

      it "defaults share purchase status to pending" do
        result = described_class.call(params)
        expect(result.share_purchases.first).to be_pending
      end
    end
  end
end
