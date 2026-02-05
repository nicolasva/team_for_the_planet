Feature: Individual service management
  As a system
  I want to use IndividualService
  So that I can manage individuals in a centralized way

  Scenario: Create an individual via the service
    When I create an individual "Jean" "Dupont" via the service
    Then the individual should be saved
    And the individual should have first name "Jean"
    And the individual should have last name "Dupont"

  Scenario: Create an individual as shareholder via the service
    When I create an individual "Marie" "Martin" as shareholder via the service
    Then the individual should be saved
    And the individual should be a shareholder

  Scenario: Update an individual via the service
    Given an existing individual "Pierre" "Bernard"
    When I update the first name to "Paul" via the service
    Then the individual should have first name "Paul"

  Scenario: Delete an individual via the service
    Given an existing individual "Sophie" "Petit"
    When I delete the individual via the service
    Then the individual should no longer exist

  Scenario: List all individuals via the service
    Given 3 existing individuals
    When I list all individuals via the service
    Then I should get 3 individuals
