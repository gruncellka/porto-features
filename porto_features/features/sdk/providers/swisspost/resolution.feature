@sdk
@provider:swisspost
Feature: Swiss Post resolution
  As a developer
  I want to resolve product, zone, and weight tier from country code and weight
  So that I can determine the correct product and zone for a letter

  Background:
    Given provider is "swisspost"
    And I have a Porto SDK client initialized
    And I have access to porto-data

  Scenario: Resolve domestic A-Post standardbrief
    Given I want to send a letter to country "CH"
    And the letter weight is 20 grams
    When I resolve the letter
    Then I should get product with id "a_post_standardbrief"
    And I should get zone with id "domestic"
    And I should get weight tier "W0020"
    And the resolution should be valid

  Scenario: Fastest preference selects A-Post
    Given I want to send a letter to country "CH"
    And the letter weight is 20 grams
    And delivery preference is "fastest"
    When I resolve the letter
    Then I should get product with id "a_post_standardbrief"

  Scenario: Economy preference selects B-Post
    Given I want to send a letter to country "CH"
    And the letter weight is 20 grams
    And delivery preference is "economy"
    When I resolve the letter
    Then I should get product with id "b_post_standardbrief"

  Scenario: Thick domestic letter attaches the thickness surcharge
    Given the reference instant is "2026-06-01T12:00:00Z"
    And I want to send a letter to country "CH"
    And the letter weight is 20 grams
    And product id is "a_post_standardbrief"
    And the letter thickness is 25 mm
    When I resolve the letter
    Then the resolved Porto should include service id "zuschlag_dicke"

  Scenario: Omitted thickness still resolves and informs the bound
    Given the reference instant is "2026-06-01T12:00:00Z"
    And I want to send a letter to country "CH"
    And the letter weight is 20 grams
    And product id is "a_post_standardbrief"
    When I resolve the letter
    Then the resolution should be valid
    And the resolved Porto should have format thickness max 50
    And the resolved Porto should not include service id "zuschlag_dicke"

  Scenario: Thickness surcharge ends on the successor day
    Given the reference instant is "2027-01-01T12:00:00Z"
    And I want to send a letter to country "CH"
    And the letter weight is 20 grams
    And product id is "a_post_standardbrief"
    And the letter thickness is 25 mm
    When I resolve the letter
    Then the resolution is rejected

  Scenario: Omitted thickness on the successor day still informs the bound
    Given the reference instant is "2027-01-01T12:00:00Z"
    And I want to send a letter to country "CH"
    And the letter weight is 20 grams
    And product id is "a_post_standardbrief"
    When I resolve the letter
    Then the resolution should be valid
    And the resolved Porto should have format thickness max 20
    And the resolved Porto should not include service id "zuschlag_dicke"
