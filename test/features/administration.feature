@wip
Feature: Stammdaten und Genre-Zuordnung administrieren
  Als Administrator möchte ich Genres, Verlage und Sprachen pflegen und Redakteure Genres
  zuordnen, damit Katalog und Berechtigungen konsistent bleiben.

  Background:
    Given "frida" hat die Rolle "Administrator"

  @ADMIN-001
  Scenario: Administrator legt ein Untergenre an
    Given das Genre "Belletristik > Krimi" existiert
    When "frida" das Untergenre "Skandinavien" unter "Belletristik > Krimi" anlegt
    Then ist das Genre "Belletristik > Krimi > Skandinavien" für Bücher auswählbar

  @ADMIN-002
  Scenario: Verwendetes Genre kann nicht gelöscht werden
    Given dem Genre "Belletristik > Krimi > Skandinavien" ist mindestens ein Buch zugeordnet
    When "frida" das Genre "Belletristik > Krimi > Skandinavien" löscht
    Then wird das Löschen mit dem Hinweis "Genre wird noch verwendet" abgelehnt

  @ADMIN-003
  Scenario Outline: Administrator pflegt Verlage und Sprachen
    When "frida" <stammdatum> "<wert>" anlegt
    Then ist "<wert>" bei der Erfassung von Büchern auswählbar

    Examples:
      | stammdatum      | wert              |
      | den Verlag      | Nordlicht Verlag  |
      | die Sprache     | Schwedisch        |

  @ADMIN-004
  Scenario: Administrator ordnet einem Redakteur ein Genre zu
    Given "bob" ist nur dem Genre "Sachbuch" zugeordnet
    When "frida" "bob" zusätzlich dem Genre "Belletristik > Krimi" zuordnet
    Then darf "bob" Entwürfe im Genre "Belletristik > Krimi > Skandinavien" bearbeiten

  @ADMIN-005
  Scenario: Entzug einer Genre-Zuordnung entzieht die Bearbeitungsberechtigung
    Given "bob" ist den Genres "Sachbuch" und "Belletristik > Krimi" zugeordnet
    When "frida" die Zuordnung von "bob" zu "Belletristik > Krimi" entfernt
    Then darf "bob" keine Entwürfe im Genre "Belletristik > Krimi" mehr bearbeiten

  @ADMIN-006
  Scenario: Nur Administratoren pflegen Stammdaten
    When "alice" das Genre "Belletristik > Fantasy" anlegt
    Then wird das Anlegen mit dem Hinweis "Keine Berechtigung" abgelehnt

  @ADMIN-007
  Scenario: Einem Buch zugeordneter Autor kann nicht gelöscht werden
    Given der Autor "Lena Berg" ist dem Buch "Nachtfrost" zugeordnet
    When "alice" den Autor "Lena Berg" löscht
    Then wird das Löschen mit dem Hinweis "Autor ist Büchern zugeordnet" abgelehnt
