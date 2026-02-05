Feature: Share purchase management
  As a system
  I want to manage share purchases
  So that I can track shareholder investments

  Background:
    Given an existing shareholder

  Scenario: Create a valid share purchase
    When a purchase of 10 shares is made on "2024-06-15"
    Then the purchase should be valid
    And the purchase should be pending by default

  Scenario: A purchase without quantity is invalid
    When a purchase without quantity is made
    Then the purchase should not be valid
    And there should be an error on field "quantity"

  Scenario: A purchase with negative quantity is invalid
    When a purchase of -5 shares is made
    Then the purchase should not be valid

  Scenario: A purchase with quantity of 0 is invalid
    When a purchase of 0 shares is made
    Then the purchase should not be valid

  Scenario: A purchase without date is invalid
    When a purchase of 10 shares is made without date
    Then the purchase should not be valid
    And there should be an error on field "purchased_at"

  Scenario: Confirm a purchase after capital increase
    Given a pending purchase of 10 shares
    When the purchase is confirmed
    Then the purchase should have confirmed status

  Scenario: Filter purchases by year (vintage badges)
    Given a purchase made in 2023
    And a purchase made in 2024
    And a purchase made in 2025
    When I filter purchases for year 2024
    Then I should get only the 2024 purchase
