@wip
Feature: Serverseitige Durchsetzung von Rollen- und Statusregeln
  Kein Benutzer kann eine Aktion ausführen, die seiner Rolle oder dem Buchstatus
  widerspricht – auch nicht durch direkten Aufruf unter Umgehung der Oberfläche.

  @AUTH-001
  Scenario Outline: Unerlaubte direkte Aufrufe werden abgelehnt und ändern nichts
    Given das Buch "Nachtfrost" hat den Status "<status>"
    When "<benutzer>" die Aktion "<aktion>" für "Nachtfrost" direkt aufruft
    Then wird der Aufruf abgelehnt
    And Status, Daten und Statushistorie von "Nachtfrost" bleiben unverändert

    Examples:
      | benutzer | status         | aktion         |
      | karl     | Entwurf        | Einreichen     |
      | karl     | Entwurf        | Bestellen      |
      | alice    | In Prüfung     | Freigeben      |
      | bob      | Entwurf        | Einreichen     |
      | clara    | Entwurf        | Titel ändern   |
      | erik     | Veröffentlicht | Archivieren    |
      | alice    | Veröffentlicht | Archivieren    |
      | frida    | In Prüfung     | Archivieren    |

  @AUTH-002
  Scenario: Nicht angemeldete Benutzer haben keinen Zugriff
    When ein nicht angemeldeter Benutzer die Bücherliste aufruft
    Then wird er zur Anmeldung aufgefordert

  @AUTH-003
  Scenario: Ein Benutzer mit mehreren Rollen hat die Rechte aller seiner Rollen
    Given "david" hat die Rollen "Redakteur" und "Lektor"
    And das Buch "Nachtfrost" wurde von "alice" zur Prüfung eingereicht
    When "david" das Buch "Nachtfrost" freigibt
    Then hat das Buch den Status "Freigegeben"

  @AUTH-004
  Scenario: Redakteur sieht keine Bücher außerhalb seiner Genres
    Given das Buch "Die Hanse" gehört zum Genre "Sachbuch > Geschichte" und hat den Status "Entwurf"
    When "alice" die Detailansicht von "Die Hanse" direkt aufruft
    Then erhält "alice" den Hinweis "Buch nicht gefunden"
