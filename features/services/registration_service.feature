# frozen_string_literal: true

Feature: Registration Service
  As an administrator
  I want to create multiple shareholders at once
  In order to efficiently process bulk registrations

  Background:
    Given no existing data in the database

  Scenario: Creating individuals with share purchases
    Given I have registration data with the following individuals:
      | first_name | last_name | purchases_quantity | purchases_date | purchases_status |
      | Jean       | Dupont    | 10                 | 2024-01-15     | confirmed        |
      | Marie      | Martin    | 50                 | 2023-03-20     | pending          |
    When I call the registration service
    Then the registration should be successful
    And 2 individuals should be created
    And 2 shareholders should be created
    And 2 share purchases should be created

  Scenario: Creating companies with share purchases
    Given I have registration data with the following companies:
      | name        | purchases_quantity | purchases_date | purchases_status |
      | Acme Corp   | 100                | 2024-02-10     | confirmed        |
      | GreenTech   | 200                | 2024-05-15     | pending          |
    When I call the registration service
    Then the registration should be successful
    And 2 companies should be created
    And 2 shareholders should be created
    And 2 share purchases should be created

  Scenario: Creating both individuals and companies
    Given I have registration data with the following individuals:
      | first_name | last_name | purchases_quantity | purchases_date | purchases_status |
      | Jean       | Dupont    | 10                 | 2024-01-15     | confirmed        |
    And I have registration data with the following companies:
      | name        | purchases_quantity | purchases_date | purchases_status |
      | Acme Corp   | 100                | 2024-02-10     | confirmed        |
    When I call the registration service
    Then the registration should be successful
    And 1 individual should be created
    And 1 company should be created
    And 2 shareholders should be created
    And 2 share purchases should be created

  Scenario: Creating shareholders without purchases
    Given I have registration data with the following individuals:
      | first_name | last_name |
      | Jean       | Dupont    |
    And I have registration data with the following companies:
      | name        |
      | Acme Corp   |
    When I call the registration service
    Then the registration should be successful
    And 1 individual should be created
    And 1 company should be created
    And 2 shareholders should be created
    And 0 share purchases should be created

  Scenario: Invalid individual data rolls back all changes
    Given I have registration data with the following individuals:
      | first_name | last_name |
      | Jean       | Dupont    |
      |            | Martin    |
    When I call the registration service
    Then the registration should fail
    And 0 individuals should be created
    And 0 shareholders should be created
    And the error should mention "individuals[1]"

  Scenario: Invalid company data rolls back all changes
    Given I have registration data with the following companies:
      | name        |
      | Acme Corp   |
      |             |
    When I call the registration service
    Then the registration should fail
    And 0 companies should be created
    And 0 shareholders should be created
    And the error should mention "companies[1]"

  Scenario: Invalid share purchase data rolls back all changes
    Given I have registration data with the following individuals:
      | first_name | last_name | purchases_quantity | purchases_date |
      | Jean       | Dupont    | -10                | 2024-01-15     |
    When I call the registration service
    Then the registration should fail
    And 0 individuals should be created
    And 0 share purchases should be created
    And the error should mention "share_purchases"

  Scenario: Empty params returns success
    Given I have empty registration data
    When I call the registration service
    Then the registration should be successful
    And 0 individuals should be created
    And 0 companies should be created
    And 0 shareholders should be created
    And 0 share purchases should be created

  Scenario: Default status is pending
    Given I have registration data with the following individuals:
      | first_name | last_name | purchases_quantity | purchases_date |
      | Jean       | Dupont    | 10                 | 2024-01-15     |
    When I call the registration service
    Then the registration should be successful
    And all share purchases should have pending status
