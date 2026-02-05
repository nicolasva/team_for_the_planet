Feature: Shareholder service management
  As a system
  I want to use ShareholderService
  So that I can manage shareholders in a centralized way

  Scenario: Create a shareholder from an individual
    Given an individual "Jean" "Dupont" without shareholder status
    When I create a shareholder for this individual via the service
    Then a shareholder should be created
    And the shareholder should be linked to the individual

  Scenario: Create a shareholder from a company
    Given a company "Acme Corp" without shareholder status
    When I create a shareholder for this company via the service
    Then a shareholder should be created
    And the shareholder should be linked to the company

  Scenario: Get shareholder statistics
    Given a shareholder with purchases
    When I request the statistics via the service
    Then I should get the total purchases count
    And I should get the shareholder total confirmed shares
    And I should get the total pending shares

  Scenario: List individuals without shareholder status
    Given 3 individuals of which 1 is a shareholder
    When I list individuals without shareholder status via the service
    Then I should get 2 individuals

  Scenario: Delete a shareholder via the service
    Given an existing shareholder with purchases
    When I delete the shareholder via the service
    Then the shareholder should no longer exist
    And the associated purchases should be deleted
