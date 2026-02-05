Feature: Shareholder management
  As a system
  I want to manage shareholders
  So that I can track their shares

  Background:
    Given an individual shareholder "Pierre" "Bernard"

  Scenario: Display the name of an individual shareholder
    Then the shareholder display name should be "Pierre Bernard"

  Scenario: Display the name of a company shareholder
    Given a company shareholder "EcoStart SAS"
    Then the company shareholder display name should be "EcoStart SAS"

  Scenario: Calculate the total confirmed shares
    Given the shareholder has purchased 10 confirmed shares
    And the shareholder has purchased 20 confirmed shares
    And the shareholder has purchased 50 pending shares
    Then the total confirmed shares should be 30

  Scenario: A shareholder without purchases has 0 confirmed shares
    Then the total confirmed shares should be 0

  Scenario: Deleting a shareholder deletes their purchases
    Given the shareholder has purchased 10 confirmed shares
    When the shareholder is deleted
    Then the share purchases should be deleted
