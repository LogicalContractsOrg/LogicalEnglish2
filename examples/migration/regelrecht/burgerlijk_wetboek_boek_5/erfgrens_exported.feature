Feature: burgerlijk_wetboek_boek_5, written by Logical English

  Scenario: centre_tree
    Given the calculation date is "2024-06-01"
    Given the following parameters:
      | municipality | gm0363 |
      | type | boom |
      | postcode | 1012 |
    When I evaluate "minimum_distance_in_centimetres" of "burgerlijk_wetboek_boek_5"
    Then output "minimum_distance_in_centimetres" equals 100
    When I evaluate "minimum_distance_in_metres" of "burgerlijk_wetboek_boek_5"
    Then output "minimum_distance_in_metres" equals 1

  Scenario: amsterdam_tree_outside_centre
    Given the calculation date is "2024-06-01"
    Given the following parameters:
      | municipality | gm0363 |
      | type | boom |
      | postcode | 1081 |
    When I evaluate "minimum_distance_in_centimetres" of "burgerlijk_wetboek_boek_5"
    Then output "minimum_distance_in_centimetres" equals 200
    When I evaluate "minimum_distance_in_metres" of "burgerlijk_wetboek_boek_5"
    Then output "minimum_distance_in_metres" equals 2

  Scenario: amsterdam_hedge
    Given the calculation date is "2024-06-01"
    Given the following parameters:
      | municipality | gm0363 |
      | type | heg_of_heester |
    When I evaluate "minimum_distance_in_centimetres" of "burgerlijk_wetboek_boek_5"
    Then output "minimum_distance_in_centimetres" equals 50
    When I evaluate "minimum_distance_in_metres" of "burgerlijk_wetboek_boek_5"
    Then output "minimum_distance_in_metres" equals 0.5

  Scenario: other_tree
    Given the calculation date is "2024-06-01"
    Given the following parameters:
      | municipality | gm9999 |
      | type | boom |
    When I evaluate "minimum_distance_in_centimetres" of "burgerlijk_wetboek_boek_5"
    Then output "minimum_distance_in_centimetres" equals 200
    When I evaluate "minimum_distance_in_metres" of "burgerlijk_wetboek_boek_5"
    Then output "minimum_distance_in_metres" equals 2

  Scenario: other_hedge
    Given the calculation date is "2024-06-01"
    Given the following parameters:
      | municipality | gm9999 |
      | type | heg_of_heester |
    When I evaluate "minimum_distance_in_centimetres" of "burgerlijk_wetboek_boek_5"
    Then output "minimum_distance_in_centimetres" equals 50
    When I evaluate "minimum_distance_in_metres" of "burgerlijk_wetboek_boek_5"
    Then output "minimum_distance_in_metres" equals 0.5

  Scenario: consent
    Given the calculation date is "2024-06-01"
    Given the following parameters:
      | municipality | gm9999 |
      | type | boom |
      | consent | true |
      | openness | false |
    When I evaluate "permission" of "burgerlijk_wetboek_boek_5"
    Then output "permission" is true

  Scenario: public_road
    Given the calculation date is "2024-06-01"
    Given the following parameters:
      | municipality | gm9999 |
      | type | boom |
      | consent | false |
      | openness | true |
    When I evaluate "permission" of "burgerlijk_wetboek_boek_5"
    Then output "permission" is true

  Scenario: neither
    Given the calculation date is "2024-06-01"
    Given the following parameters:
      | municipality | gm9999 |
      | type | boom |
      | consent | false |
      | openness | false |
    When I evaluate "permission" of "burgerlijk_wetboek_boek_5"
    Then output "permission" is false

  Scenario: no_data_permission
    Given the calculation date is "2024-06-01"
    Given the following parameters:
      | municipality | gm9999 |
      | type | boom |
    When I evaluate "permission" of "burgerlijk_wetboek_boek_5"
    Then output "permission" is unknown

  Scenario: not_higher
    Given the calculation date is "2024-06-01"
    Given the following parameters:
      | municipality | gm9999 |
      | type | heg_of_heester |
      | height_above_the_wall | false |
    When I evaluate "objection_right" of "burgerlijk_wetboek_boek_5"
    Then output "objection_right" is false

  Scenario: higher
    Given the calculation date is "2024-06-01"
    Given the following parameters:
      | municipality | gm9999 |
      | type | heg_of_heester |
      | height_above_the_wall | true |
    When I evaluate "objection_right" of "burgerlijk_wetboek_boek_5"
    Then output "objection_right" is true

  Scenario: no_data_height
    Given the calculation date is "2024-06-01"
    Given the following parameters:
      | municipality | gm9999 |
      | type | heg_of_heester |
    When I evaluate "objection_right" of "burgerlijk_wetboek_boek_5"
    Then output "objection_right" is unknown

  Scenario: damage_after_summons
    Given the calculation date is "2024-06-01"
    Given the following parameters:
      | municipality | gm9999 |
      | type | boom |
      | summons_date | 2024-01-01 |
      | damage_date | 2024-03-01 |
    When I evaluate "compensability" of "burgerlijk_wetboek_boek_5"
    Then output "compensability" is true

  Scenario: damage_before_summons
    Given the calculation date is "2024-06-01"
    Given the following parameters:
      | municipality | gm9999 |
      | type | boom |
      | summons_date | 2024-03-01 |
      | damage_date | 2024-01-01 |
    When I evaluate "compensability" of "burgerlijk_wetboek_boek_5"
    Then output "compensability" is false

  Scenario: no_summons
    Given the calculation date is "2024-06-01"
    Given the following parameters:
      | municipality | gm9999 |
      | type | boom |
      | damage_date | 2024-03-01 |
    When I evaluate "compensability" of "burgerlijk_wetboek_boek_5"
    Then output "compensability" is unknown

  Scenario: no_damage_date
    Given the calculation date is "2024-06-01"
    Given the following parameters:
      | municipality | gm9999 |
      | type | boom |
      | summons_date | 2024-01-01 |
    When I evaluate "compensability" of "burgerlijk_wetboek_boek_5"
    Then output "compensability" is unknown

