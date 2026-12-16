@wip
Feature: Demo-Benutzer und Beispieldaten
  Für die Vorführung stehen feste Testbenutzer und realistische Beispieldaten bereit.

  @DEMO-001
  Scenario: Demo-Benutzer sind mit ihren Rollen verfügbar
    When die Anwendung mit Beispieldaten gestartet wird
    Then stehen folgende Demo-Benutzer zur Verfügung:
      | benutzer | rollen            | genres       |
      | alice    | Redakteur         | Belletristik |
      | bob      | Redakteur         | Sachbuch     |
      | clara    | Lektor            |              |
      | david    | Redakteur, Lektor | Belletristik |
      | erik     | Vertrieb          |              |
      | frida    | Administrator     |              |
      | karl     | Kunde             |              |

  @DEMO-002
  Scenario: Beispieldaten haben realistischen Umfang
    When die Anwendung mit Beispieldaten gestartet wird
    Then enthält der Katalog mindestens 30 Bücher und mindestens 15 Autoren
    And die Genre-Hierarchie hat mindestens drei Ebenen
    And jeder der fünf Status ist mit mindestens einem Buch vertreten

  @DEMO-003
  Scenario: Beispieldaten decken die Sonderfälle der Vorführung ab
    When die Anwendung mit Beispieldaten gestartet wird
    Then gibt es mindestens ein Buch mit mehreren Autoren
    And mindestens ein freigegebenes Buch mit Erscheinungsdatum in der Zukunft
    And mindestens ein zurückgewiesenes Buch mit Begründung
    And mindestens ein veröffentlichtes Buch mit niedrigem Lagerbestand
    And mindestens ein von "david" eingereichtes Buch in Prüfung

  @DEMO-004
  Scenario: Vollständiger Durchlauf mit den Demo-Benutzern
    Given das Erscheinungsdatum des neuen Buches liegt in der Vergangenheit
    When "alice" ein Buch anlegt und zur Prüfung einreicht
    And "clara" das Buch mit Begründung zurückweist
    And "alice" das Buch korrigiert und erneut einreicht
    And "clara" das Buch freigibt
    And "karl" ein Exemplar des Buches bestellt
    Then ist die Bestellung bestätigt und der Lagerbestand um 1 reduziert
    And die Statushistorie des Buches zeigt alle Statuswechsel
