@wip
Feature: Katalog durchsuchen und Bücher bestellen
  Als Kunde möchte ich veröffentlichte Bücher finden und bestellen.

  Background:
    Given der Kunde "karl" ist angemeldet
    And der Katalog enthält Bücher in den Status "Entwurf", "In Prüfung", "Freigegeben", "Veröffentlicht" und "Archiviert"

  @SHOP-001
  Scenario: Kunde sieht nur veröffentlichte Bücher
    When "karl" den Katalog öffnet
    Then enthält die Liste ausschließlich Bücher mit dem Status "Veröffentlicht"

  @SHOP-002
  Scenario: Direkter Zugriff auf ein nicht veröffentlichtes Buch wird verweigert
    Given das Buch "Sturmzeit" hat den Status "Entwurf"
    When "karl" die Detailansicht von "Sturmzeit" direkt aufruft
    Then erhält "karl" den Hinweis "Buch nicht gefunden"

  @SHOP-003
  Scenario: Filter nach Genre schließt Untergenres ein
    Given das veröffentlichte Buch "Nachtfrost" gehört zum Genre "Belletristik > Krimi > Skandinavien"
    When "karl" nach dem Genre "Belletristik > Krimi" filtert
    Then ist "Nachtfrost" in den Ergebnissen enthalten

  @SHOP-004
  Scenario Outline: Kunde filtert den Katalog
    When "karl" nach <kriterium> "<wert>" filtert
    Then enthalten die Ergebnisse nur veröffentlichte Bücher, die dem Kriterium <kriterium> "<wert>" entsprechen

    Examples:
      | kriterium   | wert          |
      | Autor       | Lena Berg     |
      | Sprache     | Deutsch       |
      | Format      | E-Book        |
      | Preisspanne | 10,00–20,00 € |

  @SHOP-005
  Scenario: Kunde sucht per Freitext
    When "karl" nach "Fjord" sucht
    Then enthalten die Ergebnisse alle veröffentlichten Bücher, deren Titel, Untertitel, Autorname, ISBN oder Schlagworte "Fjord" enthalten

  @SHOP-006
  Scenario: Bestellung bei ausreichendem Bestand reduziert den Lagerbestand
    Given das veröffentlichte Buch "Nachtfrost" hat einen Lagerbestand von 10
    When "karl" 3 Exemplare von "Nachtfrost" bestellt
    Then wird die Bestellung bestätigt
    And der Lagerbestand von "Nachtfrost" beträgt 7

  @SHOP-007
  Scenario: Bestellung bei unzureichendem Bestand wird abgelehnt
    Given das veröffentlichte Buch "Nachtfrost" hat einen Lagerbestand von 2
    When "karl" 3 Exemplare von "Nachtfrost" bestellt
    Then wird die Bestellung mit dem Hinweis "Nicht genügend Bestand" abgelehnt
    And der Lagerbestand von "Nachtfrost" beträgt 2

  @SHOP-008
  Scenario: Bestellmenge muss mindestens 1 sein
    When "karl" 0 Exemplare von "Nachtfrost" bestellt
    Then wird die Bestellung mit dem Hinweis "Menge muss mindestens 1 sein" abgelehnt

  @SHOP-009
  Scenario: Gleichzeitige Bestellungen des letzten Exemplars
    Given das veröffentlichte Buch "Nachtfrost" hat einen Lagerbestand von 1
    When "karl" und ein weiterer Kunde gleichzeitig je 1 Exemplar von "Nachtfrost" bestellen
    Then wird genau eine Bestellung bestätigt
    And der Lagerbestand von "Nachtfrost" beträgt 0
