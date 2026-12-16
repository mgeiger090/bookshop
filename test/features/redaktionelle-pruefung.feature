@wip
Feature: Redaktionelle Prüfung mit Vier-Augen-Prinzip
  Als Lektor möchte ich eingereichte Bücher freigeben oder mit Begründung zurückweisen,
  damit nur geprüfte Bücher in den Katalog gelangen.

  Background:
    Given "clara" hat die Rolle "Lektor"
    And das Buch "Nachtfrost" wurde von "alice" zur Prüfung eingereicht
    And das Erscheinungsdatum von "Nachtfrost" liegt in der Zukunft

  @REVIEW-001
  Scenario: Lektor sieht alle Bücher in Prüfung unabhängig vom Genre
    Given das Buch "Die Hanse" im Genre "Sachbuch > Geschichte" hat den Status "In Prüfung"
    When "clara" die Liste der Bücher in Prüfung öffnet
    Then enthält die Liste "Nachtfrost" und "Die Hanse"

  @REVIEW-002
  Scenario: Lektor gibt ein Buch frei
    When "clara" das Buch "Nachtfrost" freigibt
    Then hat das Buch den Status "Freigegeben"
    And die Statushistorie enthält einen Eintrag "In Prüfung → Freigegeben" mit Zeitpunkt und Person "clara"

  @REVIEW-003
  Scenario: Lektor weist ein Buch mit Begründung zurück
    When "clara" das Buch "Nachtfrost" mit der Begründung "Klappentext zu kurz" zurückweist
    Then hat das Buch den Status "Entwurf"
    And die Statushistorie enthält einen Eintrag "In Prüfung → Entwurf" mit Person "clara" und Kommentar "Klappentext zu kurz"

  @REVIEW-004
  Scenario: Zurückweisen ohne Begründung ist nicht möglich
    When "clara" das Buch "Nachtfrost" ohne Begründung zurückweist
    Then wird das Zurückweisen mit dem Hinweis "Begründung erforderlich" abgelehnt
    And das Buch hat weiterhin den Status "In Prüfung"

  @REVIEW-005
  Scenario: Redakteur sieht die Begründung der Zurückweisung
    Given "clara" hat "Nachtfrost" mit der Begründung "Klappentext zu kurz" zurückgewiesen
    When "alice" die Detailansicht von "Nachtfrost" öffnet
    Then sieht "alice" die Begründung "Klappentext zu kurz"

  @REVIEW-006
  Scenario: Wer ein Buch eingereicht hat, darf es nicht freigeben
    Given "david" hat die Rollen "Redakteur" und "Lektor"
    And das Buch "Fjordlicht" wurde von "david" zur Prüfung eingereicht
    When "david" das Buch "Fjordlicht" freigibt
    Then wird die Freigabe mit dem Hinweis "Vier-Augen-Prinzip: eigene Bücher können nicht freigegeben werden" abgelehnt
    And das Buch hat weiterhin den Status "In Prüfung"

  @REVIEW-007
  Scenario: Wer ein Buch zuletzt bearbeitet hat, darf es nicht freigeben
    Given "david" hat die Rollen "Redakteur" und "Lektor"
    And "david" hat den Entwurf "Fjordlicht" zuletzt bearbeitet
    And "alice" hat "Fjordlicht" zur Prüfung eingereicht
    When "david" das Buch "Fjordlicht" freigibt
    Then wird die Freigabe mit dem Hinweis "Vier-Augen-Prinzip: eigene Bücher können nicht freigegeben werden" abgelehnt

  @REVIEW-008
  Scenario: Ein anderer Lektor darf ein Buch eines Redakteur-Lektors freigeben
    Given das Buch "Fjordlicht" wurde von "david" zur Prüfung eingereicht
    When "clara" das Buch "Fjordlicht" freigibt
    Then hat das Buch den Status "Freigegeben"

  @REVIEW-009
  Scenario: Lektor bearbeitet keine Metadaten
    When "clara" den Titel von "Nachtfrost" ändert
    Then wird die Änderung mit dem Hinweis "Keine Berechtigung" abgelehnt

  @REVIEW-010
  Scenario: Nur Bücher in Prüfung können freigegeben werden
    Given das Buch "Sturmzeit" hat den Status "Entwurf"
    When "clara" das Buch "Sturmzeit" freigibt
    Then wird die Freigabe mit dem Hinweis "Aktion im aktuellen Status nicht erlaubt" abgelehnt
