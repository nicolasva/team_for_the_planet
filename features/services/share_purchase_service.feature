Feature: Share purchase service management
  As a system
  I want to use SharePurchaseService
  So that I can manage share purchases in a centralized way

  Scenario: Create a share purchase via the service
    Given an existing shareholder for purchases
    When I create a purchase of 50 shares via the service
    Then the purchase should be saved
    And the purchase should have quantity of 50

  Scenario: Confirm a purchase via the service
    Given a pending share purchase
    When I confirm the purchase via the service
    Then the purchase should be confirmed

  Scenario: Confirm multiple purchases in batch
    Given 3 pending share purchases
    When I confirm all purchases in batch via the service
    Then all purchases should be confirmed

  Scenario: Filter purchases by year via the service
    Given purchases in 2023 and 2024
    When I filter purchases for year 2024 via the service
    Then I should get only the 2024 purchases

  Scenario: Get global statistics
    Given multiple confirmed and pending purchases
    When I request global statistics via the service
    Then I should get the total purchases count
    And I should get the confirmed purchases count
    And I should get the total confirmed shares
