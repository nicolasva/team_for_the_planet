# frozen_string_literal: true

Feature: Badge Service
  As a system administrator
  I want to assign badges to shareholders
  So that they are rewarded for their investment

  Background:
    Given no existing badge data in the database

  # Badge Fourmi (1 action)
  Scenario: Shareholder with 1 share gets fourmi badge
    Given a shareholder with 1 confirmed share
    When I assign financial badges to the shareholder
    Then the shareholder should have the "fourmi" badge
    And the shareholder should not have the "luciole" badge
    And the shareholder should not have the "abeille" badge

  # Badge Luciole (10 actions)
  Scenario: Shareholder with 10 shares gets fourmi and luciole badges
    Given a shareholder with 10 confirmed shares
    When I assign financial badges to the shareholder
    Then the shareholder should have the "fourmi" badge
    And the shareholder should have the "luciole" badge
    And the shareholder should not have the "abeille" badge

  # Badge Abeille (50 actions)
  Scenario: Shareholder with 50 shares gets all three badges (cumulative)
    Given a shareholder with 50 confirmed shares
    When I assign financial badges to the shareholder
    Then the shareholder should have the "fourmi" badge
    And the shareholder should have the "luciole" badge
    And the shareholder should have the "abeille" badge

  # Pending shares don't count
  Scenario: Shareholder with only pending shares gets no badges
    Given a shareholder with 100 pending shares
    When I assign financial badges to the shareholder
    Then the shareholder should have 0 financial badges

  # Badges are not duplicated
  Scenario: Badges are not duplicated when already assigned
    Given a shareholder with 10 confirmed shares
    And the shareholder already has the "fourmi" badge
    When I assign financial badges to the shareholder
    Then the shareholder should have exactly 2 financial badges

  # Progressive badge acquisition
  Scenario: Shareholder acquires new badge after buying more shares
    Given a shareholder with 10 confirmed shares
    When I assign financial badges to the shareholder
    Then the shareholder should not have the "abeille" badge
    When the shareholder buys 40 more confirmed shares
    And I assign financial badges to the shareholder
    Then the shareholder should have the "abeille" badge

  # Vintage badge
  Scenario: Shareholder gets vintage badge based on first purchase year
    Given a shareholder with a confirmed purchase in year 2023
    When I assign vintage badge to the shareholder
    Then the shareholder should have the vintage badge "2023"

  # Vintage badge uses earliest year
  Scenario: Vintage badge uses the earliest purchase year
    Given a shareholder with confirmed purchases in years 2023 and 2024
    When I assign vintage badge to the shareholder
    Then the shareholder should have the vintage badge "2023"
    And the shareholder should not have the vintage badge "2024"

  # Mass assignment
  Scenario: Bulk assign badges to all shareholders
    Given 3 shareholders with the following confirmed shares:
      | shares |
      | 5      |
      | 15     |
      | 60     |
    When I bulk assign financial badges to all shareholders
    Then a total of 6 badges should be assigned

  # Statistics
  Scenario: Badge statistics for a shareholder
    Given a shareholder with 50 confirmed shares
    And the shareholder has badges "fourmi" and "luciole"
    When I request badge statistics for the shareholder
    Then the statistics should show 2 total badges
    And the statistics should show "abeille" as missing
