@wip
Feature: Preise, Lagerbestand und Bestellungen im Vertrieb
  Als Vertrieb möchte ich Preise und Lagerbestand veröffentlichter Bücher pflegen und
  Bestellungen einsehen.

  Background:
    Given "erik" hat die Rolle "Vertrieb"
    And das Buch "Nachtfrost" hat den Status "Veröffentlicht" und den Preis 18,00 EUR

  @SALES-001
  Scenario: Vertrieb ändert den Preis eines veröffentlichten Buches
    When "erik" den Preis von "Nachtfrost" auf 16,00 EUR ändert
    Then sehen Kunden für "Nachtfrost" den Preis 16,00 EUR

  @SALES-002
  Scenario: Bestehende Bestellungen behalten ihren Preis
    Given "karl" hat "Nachtfrost" zum Preis von 18,00 EUR bestellt
    When "erik" den Preis von "Nachtfrost" auf 16,00 EUR ändert
    Then weist die Bestellung von "karl" weiterhin 18,00 EUR aus

  @SALES-003
  Scenario: Vertrieb ändert den Lagerbestand
    When "erik" den Lagerbestand von "Nachtfrost" auf 25 setzt
    Then beträgt der Lagerbestand von "Nachtfrost" 25

  @SALES-004
  Scenario Outline: Ungültige Preise und Bestände werden abgelehnt
    When "erik" für "Nachtfrost" das Feld "<feld>" auf "<wert>" setzt
    Then wird die Änderung mit dem Hinweis "<hinweis>" abgelehnt

    Examples:
      | feld         | wert | hinweis                                |
      | Preis        | 0    | Preis muss größer als 0 sein           |
      | Lagerbestand | -1   | Lagerbestand darf nicht negativ sein   |

  @SALES-005
  Scenario: Vertrieb pflegt keine Preise nicht veröffentlichter Bücher
    Given das Buch "Sturmzeit" hat den Status "In Prüfung"
    When "erik" den Preis von "Sturmzeit" ändert
    Then wird die Änderung mit dem Hinweis "Aktion im aktuellen Status nicht erlaubt" abgelehnt

  @SALES-006
  Scenario: Vertrieb sieht alle Bestellungen
    Given es existieren Bestellungen mehrerer Kunden
    When "erik" die Bestellübersicht öffnet
    Then sieht "erik" alle Bestellungen mit Buch, Menge, Preis, Kunde und Zeitpunkt

  @SALES-007
  Scenario: Vertrieb sieht die Bestellungen eines Buches in der Detailansicht
    Given "karl" hat 2 Exemplare von "Nachtfrost" bestellt
    When "erik" die Detailansicht von "Nachtfrost" öffnet
    Then enthält der Abschnitt "Bestellungen" die Bestellung von "karl" über 2 Exemplare
