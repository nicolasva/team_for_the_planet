Feature: Company management
  As a system
  I want to manage companies
  So that they can become shareholders

  Scenario: Create a valid company
    Given a company with name "Acme Corp"
    Then the company should be valid

  Scenario: A company without name is invalid
    Given a company without name
    Then the company should not be valid
    And there should be an error on field "name"

  Scenario: A company can become a shareholder
    Given a registered company "GreenTech SA"
    When this company becomes a shareholder
    Then a shareholder should be created for this company
