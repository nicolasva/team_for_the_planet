Feature: Company service management
  As a system
  I want to use CompanyService
  So that I can manage companies in a centralized way

  Scenario: Create a company via the service
    When I create a company "Acme Corp" via the service
    Then the company should be saved
    And the company should have name "Acme Corp"

  Scenario: Create a company as shareholder via the service
    When I create a company "GreenTech" as shareholder via the service
    Then the company should be saved
    And the company should be a shareholder

  Scenario: Update a company via the service
    Given an existing company "Old Corp"
    When I update the name to "New Corp" via the service
    Then the company should have name "New Corp"

  Scenario: Delete a company via the service
    Given an existing company "ToBe Deleted"
    When I delete the company via the service
    Then the company should no longer exist

  Scenario: List all companies via the service
    Given 5 existing companies
    When I list all companies via the service
    Then I should get 5 companies
