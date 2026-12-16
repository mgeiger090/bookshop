@wip
Feature: Bücher und Autoren erfassen und zur Prüfung einreichen
  Als Redakteur möchte ich Bücher und Autoren in meinen Genres erfassen und vollständige
  Entwürfe zur Prüfung einreichen, damit sie redaktionell freigegeben werden können.

  Background:
    Given der Redakteur "alice" ist dem Genre "Belletristik" zugeordnet

  @EDIT-001
  Scenario: Redakteur legt ein Buch als Entwurf an
    When "alice" ein Buch "Nachtfrost" im Genre "Belletristik > Krimi > Skandinavien" anlegt
    Then hat das Buch den Status "Entwurf"
    And "alice" ist als letzter Bearbeiter des Buches vermerkt

  @EDIT-002
  Scenario Outline: ISBN-13 wird mit Prüfziffer validiert
    When "alice" für einen Entwurf die ISBN "<isbn>" speichert
    Then wird die ISBN <ergebnis>

    Examples:
      | isbn              | ergebnis                                                   |
      | 978-3-16-148410-0 | akzeptiert                                                 |
      | 978-3-16-148410-1 | mit dem Hinweis "Prüfziffer ungültig" abgelehnt            |
      | 12345             | mit dem Hinweis "ISBN-13 muss 13 Ziffern haben" abgelehnt  |

  @EDIT-003
  Scenario: ISBN-13 muss eindeutig sein
    Given es existiert bereits ein Buch mit der ISBN "978-3-16-148410-0"
    When "alice" einen weiteren Entwurf mit der ISBN "978-3-16-148410-0" speichert
    Then wird das Speichern mit dem Hinweis "ISBN bereits vergeben" abgelehnt

  @EDIT-004
  Scenario: Mehrere Autoren werden in festgelegter Reihenfolge zugeordnet
    Given die Autoren "Lena Berg" und "Jonas Wik" existieren
    When "alice" dem Entwurf "Nachtfrost" "Lena Berg" an Position 1 und "Jonas Wik" an Position 2 zuordnet
    Then zeigt das Buch die Autoren in der Reihenfolge "Lena Berg", "Jonas Wik"

  @EDIT-005
  Scenario: Redakteur legt einen Autor als Stammdatum an
    When "alice" den Autor "Lena Berg" mit Geburtsdatum, Nationalität und Kurzbiografie anlegt
    Then kann "Lena Berg" beliebigen Büchern als Autor zugeordnet werden

  @EDIT-006
  Scenario: Sterbedatum darf nicht vor dem Geburtsdatum liegen
    When "alice" einen Autor mit Geburtsdatum "1950-05-01" und Sterbedatum "1949-01-01" speichert
    Then wird das Speichern mit dem Hinweis "Sterbedatum liegt vor Geburtsdatum" abgelehnt

  @EDIT-007
  Scenario: Vollständiger Entwurf wird zur Prüfung eingereicht
    Given der Entwurf "Nachtfrost" hat alle Pflichtmetadaten vollständig und gültig
    When "alice" den Entwurf "Nachtfrost" zur Prüfung einreicht
    Then hat das Buch den Status "In Prüfung"
    And die Statushistorie enthält einen Eintrag "Entwurf → In Prüfung" mit Zeitpunkt und Person "alice"

  @EDIT-008
  Scenario: Unvollständiger Entwurf kann nicht eingereicht werden
    Given dem Entwurf "Nachtfrost" fehlt der Klappentext
    When "alice" den Entwurf "Nachtfrost" zur Prüfung einreicht
    Then wird das Einreichen mit dem Hinweis "Pflichtfeld fehlt: Klappentext" abgelehnt
    And das Buch hat weiterhin den Status "Entwurf"

  @EDIT-009
  Scenario: Redakteur darf Bücher in Untergenres seiner Genres bearbeiten
    Given ein Entwurf im Genre "Belletristik > Krimi > Skandinavien"
    When "alice" den Titel des Entwurfs ändert
    Then wird die Änderung gespeichert

  @EDIT-010
  Scenario: Redakteur darf keine Bücher außerhalb seiner Genres bearbeiten
    Given ein Entwurf im Genre "Sachbuch > Geschichte"
    When "alice" den Titel des Entwurfs ändert
    Then wird die Änderung mit dem Hinweis "Keine Berechtigung für dieses Genre" abgelehnt

  @EDIT-011
  Scenario: Redakteur darf kein Buch in einem fremden Genre anlegen
    When "alice" ein Buch im Genre "Sachbuch > Geschichte" anlegt
    Then wird das Anlegen mit dem Hinweis "Keine Berechtigung für dieses Genre" abgelehnt

  @EDIT-012
  Scenario: Ein Buch in Prüfung kann nicht bearbeitet werden
    Given das Buch "Nachtfrost" hat den Status "In Prüfung"
    When "alice" den Titel von "Nachtfrost" ändert
    Then wird die Änderung mit dem Hinweis "Nur Entwürfe können bearbeitet werden" abgelehnt

  @EDIT-013
  Scenario: Ein Entwurf in Bearbeitung ist für andere Redakteure gesperrt
    Given das Buch "Sturmzeit" im Genre "Belletristik" hat den Status "Entwurf"
    And "alice" hat mit der Bearbeitung von "Sturmzeit" begonnen und sie noch nicht abgeschlossen
    When "david" mit der Bearbeitung von "Sturmzeit" beginnt
    Then wird die Bearbeitung mit dem Hinweis "Buch wird gerade von alice bearbeitet" abgelehnt
