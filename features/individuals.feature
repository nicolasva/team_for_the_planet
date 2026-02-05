Feature: Individual management
  As a system
  I want to manage individuals
  So that they can become shareholders

  Scenario: Create a valid individual
    Given an individual with first name "Jean" and last name "Dupont"
    Then the individual should be valid
    And the full name should be "Jean Dupont"

  Scenario: An individual without first name is invalid
    Given an individual without first name
    Then the individual should not be valid
    And there should be an error on field "first_name"

  Scenario: An individual without last name is invalid
    Given an individual without last name
    Then the individual should not be valid
    And there should be an error on field "last_name"

  Scenario: An individual can become a shareholder
    Given a registered individual "Marie" "Martin"
    When this individual becomes a shareholder
    Then a shareholder should be created for this individual
