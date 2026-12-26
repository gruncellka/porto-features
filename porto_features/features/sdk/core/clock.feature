@sdk
@core
Feature: Provider dates

  Scenario: One instant is a different provider date in Kyiv than in Berlin
    When the provider date of "2026-12-31T22:30:00Z" in "Europe/Berlin" is read
    Then the provider date is "2026-12-31"
    When the provider date of "2026-12-31T22:30:00Z" in "Europe/Paris" is read
    Then the provider date is "2026-12-31"
    When the provider date of "2026-12-31T22:30:00Z" in "Europe/Zurich" is read
    Then the provider date is "2026-12-31"
    When the provider date of "2026-12-31T22:30:00Z" in "Europe/Kyiv" is read
    Then the provider date is "2027-01-01"

  Scenario: A winter instant and a summer instant keep the provider date
    When the provider date of "2026-01-15T23:30:00Z" in "Europe/Berlin" is read
    Then the provider date is "2026-01-16"
    When the provider date of "2026-07-15T22:30:00Z" in "Europe/Berlin" is read
    Then the provider date is "2026-07-16"

  Scenario Outline: Deutsche Post at one instant ignores the system timezone
    Given provider is "deutschepost"
    And the reference instant is "2026-06-15T12:00:00Z"
    And the system timezone is "<system_timezone>"
    And I want to send a letter to country "DE"
    And the letter weight is 20 grams
    When I resolve the letter
    Then the resolved amount is 95

    Examples:
      | system_timezone  |
      | UTC              |
      | Europe/Berlin    |
      | America/New_York |

  Scenario: The last day of the old tariff keeps the old amount
    Given provider is "deutschepost"
    And the reference instant is "2026-12-31T12:00:00Z"
    And I want to send a letter to country "DE"
    And the letter weight is 20 grams
    When I resolve the letter
    Then the resolved amount is 95

  Scenario: The first day of the successor uses the new amount
    Given provider is "deutschepost"
    And the reference instant is "2027-01-01T12:00:00Z"
    And I want to send a letter to country "DE"
    And the letter weight is 20 grams
    When I resolve the letter
    Then the resolved amount is 115

  Scenario: Berlin midnight selects the successor
    Given provider is "deutschepost"
    And the reference instant is "2026-12-31T22:30:00Z"
    And I want to send a letter to country "DE"
    And the letter weight is 20 grams
    When I resolve the letter
    Then the resolved amount is 95
    Given the reference instant is "2026-12-31T23:30:00Z"
    When I resolve the letter
    Then the resolved amount is 115

  Scenario: An open unchanged row stays the same across 1 January
    Given provider is "ukrposhta"
    And the reference instant is "2027-02-01T12:00:00Z"
    And I want to send a letter to country "UA"
    And the letter weight is 50 grams
    When I resolve the letter
    Then the resolved amount is 2400

  Scenario: A future date uses the successor amount
    Given provider is "deutschepost"
    And the reference instant is "2027-02-01T12:00:00Z"
    And I want to send a letter to country "DE"
    And the letter weight is 20 grams
    When I resolve the letter
    Then the resolved amount is 115

  Scenario: A date before the catalog baseline is not current
    Given provider is "deutschepost"
    And the reference instant is "2025-06-01T12:00:00Z"
    And I want to send a letter to country "DE"
    And the letter weight is 20 grams
    When I resolve the letter
    Then the resolution is rejected

  Scenario: A service can change price without ending
    Given a service is open from "2026-01-01"
    And a service price of 100 runs from "2026-01-01" until "2027-01-01"
    And a service price of 120 runs from "2027-01-01"
    When the service is read on "2026-06-01"
    Then the service is available
    And the service amount is 100
    When the service is read on "2027-06-01"
    Then the service is available
    And the service amount is 120

  Scenario: A retired service keeps its last price for a historical date
    Given a service is available from "2026-01-01" until "2027-01-01"
    And a service price of 100 runs from "2026-01-01"
    When the service is read on "2027-06-01"
    Then the service is not available
    When the service is read on "2026-06-01"
    Then the service is available
    And the service amount is 100

  Scenario: Grossbrief keeps its id and takes the successor amount
    Given provider is "deutschepost"
    And the reference instant is "2026-12-31T12:00:00Z"
    And I want to send a letter to country "DE"
    And the letter weight is 100 grams
    When I resolve the letter
    Then I should get product with id "grossbrief"
    And the resolved amount is 180
    Given the reference instant is "2027-01-01T12:00:00Z"
    When I resolve the letter
    Then I should get product with id "grossbrief"
    And the resolved amount is 235

  Scenario: Unpinned international 100 g is ambiguous on the successor day
    Given provider is "deutschepost"
    And the reference instant is "2027-01-01T12:00:00Z"
    And I want to send a letter to country "FR"
    And the letter weight is 100 grams
    When I resolve the letter
    Then the resolution is rejected
    And I should get Porto error code "PORTO_PRODUCT_AMBIGUOUS"

  Scenario: A pinned Midibrief starts on the first successor day
    Given provider is "deutschepost"
    And the reference instant is "2026-12-31T12:00:00Z"
    And I want to send a letter to country "FR"
    And the letter weight is 100 grams
    And product id is "midibrief"
    When I resolve the letter
    Then the resolution is rejected
    Given the reference instant is "2027-01-01T12:00:00Z"
    When I resolve the letter
    Then I should get product with id "midibrief"
    And the resolved amount is 380

  Scenario: A pinned Maxibrief Ausland ends on the first successor day
    Given provider is "deutschepost"
    And the reference instant is "2026-12-31T12:00:00Z"
    And I want to send a letter to country "FR"
    And the letter weight is 1700 grams
    And product id is "maxibrief_ausland"
    When I resolve the letter
    Then I should get product with id "maxibrief_ausland"
    And the resolved amount is 1700
    Given the reference instant is "2027-01-01T12:00:00Z"
    When I resolve the letter
    Then the resolution is rejected

  Scenario: La Poste takes the successor amount on the first day
    Given provider is "laposte"
    And the reference instant is "2026-12-31T12:00:00Z"
    And I want to send a letter to country "FR"
    And the letter weight is 20 grams
    And product id is "lettre_verte"
    When I resolve the letter
    Then I should get product with id "lettre_verte"
    And the resolved amount is 152
    Given the reference instant is "2027-01-01T12:00:00Z"
    When I resolve the letter
    Then I should get product with id "lettre_verte"
    And the resolved amount is 167

  Scenario: Zurich midnight selects the Swiss successor
    Given provider is "swisspost"
    And the reference instant is "2026-12-31T22:30:00Z"
    And I want to send a letter to country "CH"
    And the letter weight is 20 grams
    And delivery preference is "fastest"
    When I resolve the letter
    Then I should get product with id "a_post_standardbrief"
    And the resolved amount is 120
    Given the reference instant is "2026-12-31T23:30:00Z"
    When I resolve the letter
    Then I should get product with id "a_post_standardbrief"
    And the resolved amount is 140

  Scenario: A pinned Swiss standard 100 g ends when that band closes
    Given provider is "swisspost"
    And the reference instant is "2026-12-31T12:00:00Z"
    And I want to send a letter to country "CH"
    And the letter weight is 100 grams
    And product id is "a_post_standardbrief"
    When I resolve the letter
    Then I should get product with id "a_post_standardbrief"
    And the resolved amount is 120
    Given the reference instant is "2027-01-01T12:00:00Z"
    When I resolve the letter
    Then the resolution is rejected

  Scenario: A pinned Swiss midi starts on the first successor day
    Given provider is "swisspost"
    And the reference instant is "2026-12-31T12:00:00Z"
    And I want to send a letter to country "CH"
    And the letter weight is 100 grams
    And product id is "a_post_midibrief"
    When I resolve the letter
    Then the resolution is rejected
    Given the reference instant is "2027-01-01T12:00:00Z"
    When I resolve the letter
    Then I should get product with id "a_post_midibrief"
    And the resolved amount is 170

  Scenario: 501 g domestic stays Maxibrief on the last old day
    Given provider is "deutschepost"
    And the reference instant is "2026-12-31T12:00:00Z"
    And I want to send a letter to country "DE"
    And the letter weight is 501 grams
    When I resolve the letter
    Then I should get product with id "maxibrief"
    And the resolved amount is 290

  Scenario: One instant keeps Deutsche Post on the old day
    Given provider is "deutschepost"
    And the reference instant is "2026-12-31T22:30:00Z"
    And I want to send a letter to country "DE"
    And the letter weight is 20 grams
    When I resolve the letter
    Then the resolved amount is 95
    Given provider is "ukrposhta"
    And I want to send a letter to country "UA"
    And the letter weight is 50 grams
    When I resolve the letter
    Then the resolved amount is 2400
