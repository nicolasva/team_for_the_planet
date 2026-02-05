# frozen_string_literal: true

# Service pour créer en masse des individus, entreprises et achats de parts
# Utilise les services existants: IndividualService, CompanyService,
# ShareholderService et SharePurchaseService
#
# Exemple d'utilisation:
#
#   params = {
#     individuals: [
#       {
#         first_name: "Jean",
#         last_name: "Dupont",
#         share_purchases: [
#           { quantity: 10, purchased_at: "2024-01-15", status: :confirmed },
#           { quantity: 20, purchased_at: "2024-06-01", status: :pending }
#         ]
#       },
#       {
#         first_name: "Marie",
#         last_name: "Martin",
#         share_purchases: [
#           { quantity: 50, purchased_at: "2023-03-20", status: :confirmed }
#         ]
#       }
#     ],
#     companies: [
#       {
#         name: "Acme Corp",
#         share_purchases: [
#           { quantity: 100, purchased_at: "2024-02-10", status: :confirmed }
#         ]
#       }
#     ]
#   }
#
#   result = RegistrationService.call(params)
#   result.success? # => true
#   result.individuals # => [Individual, Individual]
#   result.companies # => [Company]
#   result.shareholders # => [Shareholder, Shareholder, Shareholder]
#   result.share_purchases # => [SharePurchase, ...]
#
class RegistrationService
  Result = Struct.new(:success, :individuals, :companies, :shareholders, :share_purchases, :errors, keyword_init: true) do
    def success?
      success
    end

    def failure?
      !success
    end
  end

  def initialize(params)
    @params = params
    @individuals = []
    @companies = []
    @shareholders = []
    @share_purchases = []
    @errors = []
  end

  def call
    ActiveRecord::Base.transaction do
      process_individuals
      process_companies

      raise ActiveRecord::Rollback if @errors.any?
    end

    Result.new(
      success: @errors.empty?,
      individuals: @individuals,
      companies: @companies,
      shareholders: @shareholders,
      share_purchases: @share_purchases,
      errors: @errors
    )
  end

  def self.call(params)
    new(params).call
  end

  private

  # Configuration des types d'entités
  ENTITY_CONFIGS = {
    individuals: {
      service: IndividualService,
      params_builder: ->(data) { { first_name: data[:first_name], last_name: data[:last_name] } },
      collection: :@individuals
    },
    companies: {
      service: CompanyService,
      params_builder: ->(data) { { name: data[:name] } },
      collection: :@companies
    }
  }.freeze

  def process_individuals
    process_entities(:individuals)
  end

  def process_companies
    process_entities(:companies)
  end

  def process_entities(type)
    return unless @params[type]

    config = ENTITY_CONFIGS[type]

    @params[type].each_with_index do |entity_data, index|
      path = "#{type}[#{index}]"

      entity = create_entity(entity_data, path, config)
      next unless entity

      instance_variable_get(config[:collection]) << entity

      shareholder = create_shareholder_for(entity, path)
      next unless shareholder

      @shareholders << shareholder

      create_share_purchases_for(shareholder, entity_data[:share_purchases], path)
    end
  end

  def create_entity(data, path, config)
    params = config[:params_builder].call(data)
    entity = config[:service].new.create(params)

    return entity if entity.persisted?

    add_error(path, entity.errors.full_messages)
    nil
  end

  def create_shareholder_for(ownerable, path)
    shareholder = ShareholderService.new.create(ownerable)

    return shareholder if shareholder.persisted?

    add_error("#{path}.shareholder", shareholder.errors.full_messages)
    nil
  end

  def create_share_purchases_for(shareholder, purchases_data, path)
    return unless purchases_data

    purchase_service = SharePurchaseService.new

    purchases_data.each_with_index do |purchase_data, index|
      purchase = purchase_service.create(shareholder, build_purchase_params(purchase_data))

      if purchase.persisted?
        @share_purchases << purchase
      else
        add_error("#{path}.share_purchases[#{index}]", purchase.errors.full_messages)
      end
    end
  end

  def build_purchase_params(data)
    {
      quantity: data[:quantity],
      purchased_at: parse_date(data[:purchased_at]),
      status: data[:status] || :pending
    }
  end

  def add_error(path, messages)
    @errors << { path: path, errors: messages }
  end

  def parse_date(date)
    return date if date.is_a?(Date)
    return Date.parse(date) if date.is_a?(String)

    date
  end
end
