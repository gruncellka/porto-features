@sdk
@core
Feature: Catalog products and envelope match
  As a developer
  I want to list live catalog products and match an envelope to a product
  So that apps can read dated catalog facts without a weight ladder

  Background:
    Given I have a Porto SDK client initialized
    And I have access to porto-data

  Scenario: Catalog products hide Midibrief before the successor day
    Given provider is "deutschepost"
    And the reference instant is "2026-12-31T12:00:00Z"
    When I list catalog products for country "FR"
    Then catalog products should include "grossbrief"
    And catalog products should not include "midibrief"

  Scenario: Catalog products show Midibrief on the successor day
    Given provider is "deutschepost"
    And the reference instant is "2027-01-01T12:00:00Z"
    When I list catalog products for country "FR"
    Then catalog products should include "midibrief"
    And catalog product "midibrief" should have format thickness max 20

  Scenario: Envelope match is a public catalog fact
    Given provider is "deutschepost"
    When I match envelope "C5" to product "grossbrief"
    Then the match kind should be "strict_match"
