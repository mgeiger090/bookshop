@wip
Feature: Lebenszyklus und Statushistorie eines Buches
  Bücher durchlaufen die Status Entwurf → In Prüfung → Freigegeben → Veröffentlicht → Archiviert.
  Jeder Statuswechsel wird nachvollziehbar protokolliert.

  @LIFE-001
  Scenario: Freigegebenes Buch vor dem Erscheinungsdatum ist für Kunden unsichtbar
    Given das Buch "Nachtfrost" hat den Status "Freigegeben" mit einem Erscheinungsdatum in der Zukunft
    When der Kunde "karl" den Katalog durchsucht
    Then ist "Nachtfrost" nicht in den Ergebnissen enthalten

  @LIFE-002
  Scenario: Freigegebenes Buch wird am Erscheinungsdatum veröffentlicht
    Given das Buch "Nachtfrost" hat den Status "Freigegeben" mit dem Erscheinungsdatum "2027-03-01"
    When der "2027-03-01" um 00:00 Uhr deutscher Zeit erreicht ist
    Then hat das Buch spätestens 15 Minuten danach den Status "Veröffentlicht"
    And die Statushistorie enthält einen Eintrag "Freigegeben → Veröffentlicht" mit Person "System"

  @LIFE-003
  Scenario: Freigabe eines Buches mit erreichtem Erscheinungsdatum veröffentlicht es sofort
    Given das Buch "Sturmzeit" hat den Status "In Prüfung" mit einem Erscheinungsdatum in der Vergangenheit
    When "clara" das Buch "Sturmzeit" freigibt
    Then hat das Buch den Status "Veröffentlicht"
    And die Statushistorie enthält die Einträge "In Prüfung → Freigegeben" durch "clara" und "Freigegeben → Veröffentlicht" durch "System"

  @LIFE-004
  Scenario Outline: Bibliografische Daten veröffentlichter Bücher sind gesperrt
    Given das Buch "Nachtfrost" hat den Status "Veröffentlicht"
    When "<benutzer>" das Feld "<feld>" von "Nachtfrost" ändert
    Then wird die Änderung mit dem Hinweis "Bibliografische Daten veröffentlichter Bücher sind gesperrt" abgelehnt

    Examples:
      | benutzer | feld              |
      | alice    | Titel             |
      | erik     | ISBN              |
      | frida    | Erscheinungsdatum |

  @LIFE-005
  Scenario: Statushistorie zeigt alle Statuswechsel chronologisch
    Given "Nachtfrost" wurde eingereicht, zurückgewiesen, erneut eingereicht und freigegeben
    When ein berechtigter Benutzer die Detailansicht von "Nachtfrost" öffnet
    Then zeigt die Statushistorie vier Einträge in zeitlicher Reihenfolge mit Zeitpunkt, Person und ggf. Kommentar

  @LIFE-006
  Scenario: Administrator archiviert ein veröffentlichtes Buch
    Given das Buch "Nachtfrost" hat den Status "Veröffentlicht"
    When "frida" das Buch "Nachtfrost" archiviert
    Then hat das Buch den Status "Archiviert"
    And die Statushistorie enthält einen Eintrag "Veröffentlicht → Archiviert" mit Person "frida"
    And "Nachtfrost" ist für Kunden nicht mehr sichtbar

  @LIFE-007
  Scenario: Nur veröffentlichte Bücher können archiviert werden
    Given das Buch "Sturmzeit" hat den Status "Entwurf"
    When "frida" das Buch "Sturmzeit" archiviert
    Then wird das Archivieren mit dem Hinweis "Aktion im aktuellen Status nicht erlaubt" abgelehnt

  @LIFE-008
  Scenario: Archivierte Bücher sind unveränderlich
    Given das Buch "Nachtfrost" hat den Status "Archiviert"
    When "erik" den Preis von "Nachtfrost" ändert
    Then wird die Änderung mit dem Hinweis "Archivierte Bücher können nicht geändert werden" abgelehnt

  @LIFE-009
  Scenario Outline: Bücher können nicht gelöscht werden
    Given das Buch "Sturmzeit" hat den Status "<status>"
    When "<benutzer>" das Buch "Sturmzeit" löscht
    Then wird das Löschen mit dem Hinweis "Bücher können nicht gelöscht werden" abgelehnt
    And das Buch "Sturmzeit" ist unverändert vorhanden

    Examples:
      | benutzer | status         |
      | alice    | Entwurf        |
      | frida    | Veröffentlicht |
