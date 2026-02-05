# frozen_string_literal: true

require "cucumber/rails"

# Configuration de DatabaseCleaner
DatabaseCleaner.strategy = :transaction
Cucumber::Rails::Database.javascript_strategy = :truncation
