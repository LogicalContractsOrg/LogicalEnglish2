Feature: le_erfgrens, written by Logical English

  Background:
    Given the calculation date is "2024-06-01"

  Scenario: centre_tree
    Given the following parameters:
      | municipality | gm0363 |
      | type | boom |
      | postcode | 1012 |
    When I evaluate "minimum_distance_in_centimetres" of "le_erfgrens"
    Then output "minimum_distance_in_centimetres" equals 100
    When I evaluate "minimum_distance_in_metres" of "le_erfgrens"
    Then output "minimum_distance_in_metres" equals 1

  Scenario: amsterdam_tree_outside_centre
    Given the following parameters:
      | municipality | gm0363 |
      | type | boom |
      | postcode | 1081 |
    When I evaluate "minimum_distance_in_centimetres" of "le_erfgrens"
    Then output "minimum_distance_in_centimetres" equals 200
    When I evaluate "minimum_distance_in_metres" of "le_erfgrens"
    Then output "minimum_distance_in_metres" equals 2

  Scenario: amsterdam_hedge
    Given the following parameters:
      | municipality | gm0363 |
      | type | heg_of_heester |
    When I evaluate "minimum_distance_in_centimetres" of "le_erfgrens"
    Then output "minimum_distance_in_centimetres" equals 50
    When I evaluate "minimum_distance_in_metres" of "le_erfgrens"
    Then output "minimum_distance_in_metres" equals 0.5

  Scenario: other_tree
    Given the following parameters:
      | municipality | gm9999 |
      | type | boom |
    When I evaluate "minimum_distance_in_centimetres" of "le_erfgrens"
    Then output "minimum_distance_in_centimetres" equals 200
    When I evaluate "minimum_distance_in_metres" of "le_erfgrens"
    Then output "minimum_distance_in_metres" equals 2

  Scenario: other_hedge
    Given the following parameters:
      | municipality | gm9999 |
      | type | heg_of_heester |
    When I evaluate "minimum_distance_in_centimetres" of "le_erfgrens"
    Then output "minimum_distance_in_centimetres" equals 50
    When I evaluate "minimum_distance_in_metres" of "le_erfgrens"
    Then output "minimum_distance_in_metres" equals 0.5

  Scenario: consent
    Given the following parameters:
      | municipality | gm9999 |
      | type | boom |
      | consent | true |
      | openness | false |
    When I evaluate "permission" of "le_erfgrens"
    Then output "permission" is true

  Scenario: public_road
    Given the following parameters:
      | municipality | gm9999 |
      | type | boom |
      | consent | false |
      | openness | true |
    When I evaluate "permission" of "le_erfgrens"
    Then output "permission" is true

  Scenario: neither
    Given the following parameters:
      | municipality | gm9999 |
      | type | boom |
      | consent | false |
      | openness | false |
    When I evaluate "permission" of "le_erfgrens"
    Then output "permission" is false

  Scenario: no_data_permission
    Given the following parameters:
      | municipality | gm9999 |
      | type | boom |
    When I evaluate "permission" of "le_erfgrens"
    Then output "permission" is unknown

  Scenario: not_higher
    Given the following parameters:
      | municipality | gm9999 |
      | type | heg_of_heester |
      | height_above_the_wall | false |
    When I evaluate "objection_right" of "le_erfgrens"
    Then output "objection_right" is false

  Scenario: higher
    Given the following parameters:
      | municipality | gm9999 |
      | type | heg_of_heester |
      | height_above_the_wall | true |
    When I evaluate "objection_right" of "le_erfgrens"
    Then output "objection_right" is true

  Scenario: no_data_height
    Given the following parameters:
      | municipality | gm9999 |
      | type | heg_of_heester |
    When I evaluate "objection_right" of "le_erfgrens"
    Then output "objection_right" is unknown

  Scenario: damage_after_summons
    Given the following parameters:
      | municipality | gm9999 |
      | type | boom |
      | summons_date | 2024-01-01 |
      | damage_date | 2024-03-01 |
    When I evaluate "compensability" of "le_erfgrens"
    Then output "compensability" is true

  Scenario: damage_before_summons
    Given the following parameters:
      | municipality | gm9999 |
      | type | boom |
      | summons_date | 2024-03-01 |
      | damage_date | 2024-01-01 |
    When I evaluate "compensability" of "le_erfgrens"
    Then output "compensability" is false

  Scenario: no_summons
    Given the following parameters:
      | municipality | gm9999 |
      | type | boom |
      | damage_date | 2024-03-01 |
    When I evaluate "compensability" of "le_erfgrens"
    Then output "compensability" is unknown

  Scenario: no_damage_date
    Given the following parameters:
      | municipality | gm9999 |
      | type | boom |
      | summons_date | 2024-01-01 |
    When I evaluate "compensability" of "le_erfgrens"
    Then output "compensability" is unknown

