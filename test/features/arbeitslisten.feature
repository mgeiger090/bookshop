@wip
Feature: Rollenspezifische Arbeitslisten und Detailansicht
  Jede Rolle startet in einer passend vorgefilterten Liste und sieht nur Aktionen,
  die Rolle und Buchstatus erlauben.

  @LIST-001
  Scenario Outline: Startliste mit rollenspezifischem Standardfilter
    When ein Benutzer mit der Rolle "<rolle>" die Anwendung öffnet
    Then sieht er die Liste "<startliste>"

    Examples:
      | rolle         | startliste                                  |
      | Kunde         | Veröffentlichte Bücher                      |
      | Redakteur     | Meine Entwürfe und zurückgewiesenen Bücher  |
      | Lektor        | Bücher in Prüfung                           |
      | Vertrieb      | Veröffentlichte Bücher mit Bestand          |
      | Administrator | Alle Bücher                                 |

  @LIST-002
  Scenario: Zurückgewiesene Bücher sind in der Redakteursliste gekennzeichnet
    Given "clara" hat den Entwurf "Nachtfrost" von "alice" zurückgewiesen
    When "alice" ihre Startliste öffnet
    Then ist "Nachtfrost" als "zurückgewiesen" gekennzeichnet

  @LIST-003
  Scenario: Status wird farblich hervorgehoben
    When ein Administrator die Liste "Alle Bücher" öffnet
    Then wird jeder der fünf Status in einer eigenen, unterscheidbaren Farbe dargestellt

  @LIST-004
  Scenario Outline: Bücher mit niedrigem Lagerbestand werden markiert
    Given das veröffentlichte Buch "Nachtfrost" hat einen Lagerbestand von <bestand>
    When "erik" die Liste der veröffentlichten Bücher öffnet
    Then ist "Nachtfrost" <markierung>

    Examples:
      | bestand | markierung                                |
      | 5       | als "niedriger Bestand" markiert          |
      | 6       | nicht als "niedriger Bestand" markiert    |

  @LIST-005
  Scenario: Detailansicht ist gegliedert
    When "alice" die Detailansicht eines Buches in ihrem Genre öffnet
    Then sieht sie die Abschnitte "Metadaten", "Autoren" und "Statushistorie"
    And der Abschnitt "Bestellungen" wird nicht angezeigt

  @LIST-006
  Scenario Outline: Aktionen werden nur angeboten, wenn Rolle und Status es erlauben
    Given ein Buch im Genre "Belletristik" hat den Status "<status>"
    When "<benutzer>" die Detailansicht des Buches öffnet
    Then wird die Aktion "<aktion>" <sichtbarkeit>

    Examples:
      | benutzer | status         | aktion       | sichtbarkeit   |
      | alice    | Entwurf        | Einreichen   | angeboten      |
      | alice    | In Prüfung     | Einreichen   | nicht angeboten |
      | clara    | In Prüfung     | Freigeben    | angeboten      |
      | clara    | In Prüfung     | Zurückweisen | angeboten      |
      | frida    | Veröffentlicht | Archivieren  | angeboten      |
      | frida    | Freigegeben    | Archivieren  | nicht angeboten |
      | karl     | Veröffentlicht | Bestellen    | angeboten      |
      | erik     | Veröffentlicht | Bestellen    | nicht angeboten |

  @LIST-007
  Scenario: Freigeben wird bei Verstoß gegen das Vier-Augen-Prinzip nicht angeboten
    Given "david" hat das Buch "Fjordlicht" zur Prüfung eingereicht
    When "david" die Detailansicht von "Fjordlicht" öffnet
    Then wird die Aktion "Freigeben" nicht angeboten
