# Feature Specification: Buchkatalog-Verwaltung mit redaktionellem Freigabeprozess

**Feature Branch**: `feature/bookshop`

**Created**: 2026-12-16

**Status**: Draft

**Input**: User description: "Buchkatalog-Verwaltung mit redaktionellem Freigabeprozess – Ein Verlag pflegt seinen Buchkatalog in einer zentralen Anwendung. Bücher durchlaufen einen redaktionellen Prozess (Entwurf → In Prüfung → Freigegeben → Veröffentlicht → Archiviert), bevor sie für Kunden sichtbar und bestellbar werden. Rollen Kunde, Redakteur, Lektor, Vertrieb und Administrator sehen und dürfen nur, was zu ihrer Aufgabe passt; Vier-Augen-Prinzip; Statushistorie; Demo-Benutzer und realistische Beispieldaten."

> **Hinweis zur Constitution (Prinzip I)**: Alle Akzeptanzszenarien sind als Gherkin-Szenarien
> unter [test/features/](../../test/features/) versioniert. Jedes Akzeptanzkriterium in diesem
> Dokument entspricht 1:1 einem Szenario mit stabilem Tag (z. B. `@EDIT-001`). Alle Features
> sind bis zur Implementierung mit `@wip` markiert.

## Clarifications

### Session 2026-12-16

- Q: Darf ein Buch gelöscht werden, und wenn ja, von wem und in welchem Status? → A: Nein – Bücher können in keinem Status von keiner Rolle gelöscht werden; das Entfernen aus dem Katalog erfolgt ausschließlich über „Archivieren“ (`@LIFE-009`).
- Q: Was soll passieren, wenn zwei Redakteure desselben Genres gleichzeitig denselben Entwurf bearbeiten? → A: Wer zuerst mit der Bearbeitung beginnt, sperrt das Buch; andere sehen „wird gerade von X bearbeitet“ und können erst nach Speichern oder Verwerfen bearbeiten (`@EDIT-013`).
- Q: Welche Bücher, nach Status, darf jede interne Rolle lesend sehen? → A: Redakteur alle Status in seinen Genres, Lektor nur „In Prüfung“, Vertrieb „Veröffentlicht“ und „Archiviert“, Administrator alle; nicht sichtbare Bücher gelten als „nicht gefunden“ (`@AUTH-005`, `@SALES-005` angepasst).
- Q: Ab wann genau am Erscheinungsdatum soll ein freigegebenes Buch als „Veröffentlicht“ gelten und für Kunden sichtbar sein? → A: Ab 00:00 Uhr deutscher Zeit (Europe/Berlin) am Erscheinungsdatum, spätestens 15 Minuten danach (`@LIFE-002`).

## User Scenarios & Testing *(mandatory)*

### User Story 1 - Redakteur erfasst Bücher und Autoren und reicht sie ein (Priority: P1)

Ein Redakteur legt Autoren als Stammdaten und Bücher mit vollständigen Metadaten in seinen Genres
an, ordnet Autoren in der richtigen Reihenfolge zu und reicht vollständige Entwürfe zur Prüfung ein.
Unvollständige oder ungültige Angaben (z. B. falsche ISBN-Prüfziffer) werden sofort erkannt.

**Why this priority**: Ohne erfasste Bücher gibt es keinen Katalog; der Einstieg in den
redaktionellen Prozess ist die Grundlage aller weiteren Abläufe.

**Independent Test**: Mit dem Demo-Benutzer „alice“ ein Buch inkl. Autoren anlegen und einreichen;
das Buch steht danach im Status „In Prüfung“ mit Historieneintrag.

**Acceptance Scenarios**:

Gherkin: [buch-erfassung.feature](../../test/features/buch-erfassung.feature)

*Background*: **Given** der Redakteur "alice" ist dem Genre "Belletristik" zugeordnet

1. `@EDIT-001` *Redakteur legt ein Buch als Entwurf an*: **When** "alice" ein Buch "Nachtfrost" im Genre "Belletristik > Krimi > Skandinavien" anlegt, **Then** hat das Buch den Status "Entwurf", **And** "alice" ist als letzter Bearbeiter des Buches vermerkt

2. `@EDIT-002` *ISBN-13 wird mit Prüfziffer validiert*: **When** "alice" für einen Entwurf die ISBN "`<isbn>`" speichert, **Then** wird die ISBN `<ergebnis>`

   Examples:

   | isbn | ergebnis |
   | --- | --- |
   | 978-3-16-148410-0 | akzeptiert |
   | 978-3-16-148410-1 | mit dem Hinweis "Prüfziffer ungültig" abgelehnt |
   | 12345 | mit dem Hinweis "ISBN-13 muss 13 Ziffern haben" abgelehnt |

3. `@EDIT-003` *ISBN-13 muss eindeutig sein*: **Given** es existiert bereits ein Buch mit der ISBN "978-3-16-148410-0", **When** "alice" einen weiteren Entwurf mit der ISBN "978-3-16-148410-0" speichert, **Then** wird das Speichern mit dem Hinweis "ISBN bereits vergeben" abgelehnt

4. `@EDIT-004` *Mehrere Autoren werden in festgelegter Reihenfolge zugeordnet*: **Given** die Autoren "Lena Berg" und "Jonas Wik" existieren, **When** "alice" dem Entwurf "Nachtfrost" "Lena Berg" an Position 1 und "Jonas Wik" an Position 2 zuordnet, **Then** zeigt das Buch die Autoren in der Reihenfolge "Lena Berg", "Jonas Wik"

5. `@EDIT-005` *Redakteur legt einen Autor als Stammdatum an*: **When** "alice" den Autor "Lena Berg" mit Geburtsdatum, Nationalität und Kurzbiografie anlegt, **Then** kann "Lena Berg" beliebigen Büchern als Autor zugeordnet werden

6. `@EDIT-006` *Sterbedatum darf nicht vor dem Geburtsdatum liegen*: **When** "alice" einen Autor mit Geburtsdatum "1950-05-01" und Sterbedatum "1949-01-01" speichert, **Then** wird das Speichern mit dem Hinweis "Sterbedatum liegt vor Geburtsdatum" abgelehnt

7. `@EDIT-007` *Vollständiger Entwurf wird zur Prüfung eingereicht*: **Given** der Entwurf "Nachtfrost" hat alle Pflichtmetadaten vollständig und gültig, **When** "alice" den Entwurf "Nachtfrost" zur Prüfung einreicht, **Then** hat das Buch den Status "In Prüfung", **And** die Statushistorie enthält einen Eintrag "Entwurf → In Prüfung" mit Zeitpunkt und Person "alice"

8. `@EDIT-008` *Unvollständiger Entwurf kann nicht eingereicht werden*: **Given** dem Entwurf "Nachtfrost" fehlt der Klappentext, **When** "alice" den Entwurf "Nachtfrost" zur Prüfung einreicht, **Then** wird das Einreichen mit dem Hinweis "Pflichtfeld fehlt: Klappentext" abgelehnt, **And** das Buch hat weiterhin den Status "Entwurf"

9. `@EDIT-009` *Redakteur darf Bücher in Untergenres seiner Genres bearbeiten*: **Given** ein Entwurf im Genre "Belletristik > Krimi > Skandinavien", **When** "alice" den Titel des Entwurfs ändert, **Then** wird die Änderung gespeichert

10. `@EDIT-010` *Redakteur darf keine Bücher außerhalb seiner Genres bearbeiten*: **Given** ein Entwurf im Genre "Sachbuch > Geschichte", **When** "alice" den Titel des Entwurfs ändert, **Then** wird die Änderung mit dem Hinweis "Keine Berechtigung für dieses Genre" abgelehnt

11. `@EDIT-011` *Redakteur darf kein Buch in einem fremden Genre anlegen*: **When** "alice" ein Buch im Genre "Sachbuch > Geschichte" anlegt, **Then** wird das Anlegen mit dem Hinweis "Keine Berechtigung für dieses Genre" abgelehnt

12. `@EDIT-012` *Ein Buch in Prüfung kann nicht bearbeitet werden*: **Given** das Buch "Nachtfrost" hat den Status "In Prüfung", **When** "alice" den Titel von "Nachtfrost" ändert, **Then** wird die Änderung mit dem Hinweis "Nur Entwürfe können bearbeitet werden" abgelehnt

13. `@EDIT-013` *Ein Entwurf in Bearbeitung ist für andere Redakteure gesperrt*: **Given** das Buch "Sturmzeit" im Genre "Belletristik" hat den Status "Entwurf", **And** "alice" hat mit der Bearbeitung von "Sturmzeit" begonnen und sie noch nicht abgeschlossen, **When** "david" mit der Bearbeitung von "Sturmzeit" beginnt, **Then** wird die Bearbeitung mit dem Hinweis "Buch wird gerade von alice bearbeitet" abgelehnt

---

### User Story 2 - Lektor prüft Bücher nach dem Vier-Augen-Prinzip (Priority: P1)

Ein Lektor sieht alle eingereichten Bücher, gibt sie frei oder weist sie mit Begründung an den
Redakteur zurück. Wer ein Buch eingereicht oder zuletzt bearbeitet hat, darf es nicht selbst
freigeben – auch nicht, wenn er zusätzlich die Rolle Lektor besitzt.

**Why this priority**: Die Qualitätssicherung durch einen zweiten Menschen ist der Kern des
Freigabeprozesses.

**Independent Test**: Mit „clara“ ein von „alice“ eingereichtes Buch zurückweisen und ein anderes
freigeben; mit „david“ das eigene eingereichte Buch erfolglos freigeben.

**Acceptance Scenarios**:

Gherkin: [redaktionelle-pruefung.feature](../../test/features/redaktionelle-pruefung.feature)

*Background*: **Given** "clara" hat die Rolle "Lektor", **And** das Buch "Nachtfrost" wurde von "alice" zur Prüfung eingereicht, **And** das Erscheinungsdatum von "Nachtfrost" liegt in der Zukunft

1. `@REVIEW-001` *Lektor sieht alle Bücher in Prüfung unabhängig vom Genre*: **Given** das Buch "Die Hanse" im Genre "Sachbuch > Geschichte" hat den Status "In Prüfung", **When** "clara" die Liste der Bücher in Prüfung öffnet, **Then** enthält die Liste "Nachtfrost" und "Die Hanse"

2. `@REVIEW-002` *Lektor gibt ein Buch frei*: **When** "clara" das Buch "Nachtfrost" freigibt, **Then** hat das Buch den Status "Freigegeben", **And** die Statushistorie enthält einen Eintrag "In Prüfung → Freigegeben" mit Zeitpunkt und Person "clara"

3. `@REVIEW-003` *Lektor weist ein Buch mit Begründung zurück*: **When** "clara" das Buch "Nachtfrost" mit der Begründung "Klappentext zu kurz" zurückweist, **Then** hat das Buch den Status "Entwurf", **And** die Statushistorie enthält einen Eintrag "In Prüfung → Entwurf" mit Person "clara" und Kommentar "Klappentext zu kurz"

4. `@REVIEW-004` *Zurückweisen ohne Begründung ist nicht möglich*: **When** "clara" das Buch "Nachtfrost" ohne Begründung zurückweist, **Then** wird das Zurückweisen mit dem Hinweis "Begründung erforderlich" abgelehnt, **And** das Buch hat weiterhin den Status "In Prüfung"

5. `@REVIEW-005` *Redakteur sieht die Begründung der Zurückweisung*: **Given** "clara" hat "Nachtfrost" mit der Begründung "Klappentext zu kurz" zurückgewiesen, **When** "alice" die Detailansicht von "Nachtfrost" öffnet, **Then** sieht "alice" die Begründung "Klappentext zu kurz"

6. `@REVIEW-006` *Wer ein Buch eingereicht hat, darf es nicht freigeben*: **Given** "david" hat die Rollen "Redakteur" und "Lektor", **And** das Buch "Fjordlicht" wurde von "david" zur Prüfung eingereicht, **When** "david" das Buch "Fjordlicht" freigibt, **Then** wird die Freigabe mit dem Hinweis "Vier-Augen-Prinzip: eigene Bücher können nicht freigegeben werden" abgelehnt, **And** das Buch hat weiterhin den Status "In Prüfung"

7. `@REVIEW-007` *Wer ein Buch zuletzt bearbeitet hat, darf es nicht freigeben*: **Given** "david" hat die Rollen "Redakteur" und "Lektor", **And** "david" hat den Entwurf "Fjordlicht" zuletzt bearbeitet, **And** "alice" hat "Fjordlicht" zur Prüfung eingereicht, **When** "david" das Buch "Fjordlicht" freigibt, **Then** wird die Freigabe mit dem Hinweis "Vier-Augen-Prinzip: eigene Bücher können nicht freigegeben werden" abgelehnt

8. `@REVIEW-008` *Ein anderer Lektor darf ein Buch eines Redakteur-Lektors freigeben*: **Given** das Buch "Fjordlicht" wurde von "david" zur Prüfung eingereicht, **When** "clara" das Buch "Fjordlicht" freigibt, **Then** hat das Buch den Status "Freigegeben"

9. `@REVIEW-009` *Lektor bearbeitet keine Metadaten*: **When** "clara" den Titel von "Nachtfrost" ändert, **Then** wird die Änderung mit dem Hinweis "Keine Berechtigung" abgelehnt

10. `@REVIEW-010` *Nur Bücher in Prüfung können freigegeben werden*: **Given** das Buch "Sturmzeit" hat den Status "Entwurf", **When** "clara" das Buch "Sturmzeit" freigibt, **Then** wird die Freigabe mit dem Hinweis "Aktion im aktuellen Status nicht erlaubt" abgelehnt

---

### User Story 3 - Lebenszyklus und Statushistorie (Priority: P1)

Freigegebene Bücher werden am Erscheinungsdatum automatisch veröffentlicht. Veröffentlichte Bücher
sind bibliografisch gesperrt, Administratoren archivieren sie. Jeder Statuswechsel ist mit
Zeitpunkt, Person und ggf. Kommentar nachvollziehbar.

**Why this priority**: Die Statusregeln garantieren, dass Kunden nur geprüfte, erschienene Bücher
sehen, und machen den Prozess revisionssicher.

**Independent Test**: Ein freigegebenes Buch mit Erscheinungsdatum in der Vergangenheit ist sofort
veröffentlicht; Änderung des Titels wird abgelehnt; Archivierung durch „frida“ entfernt es aus dem
Kundenkatalog.

**Acceptance Scenarios**:

Gherkin: [lebenszyklus.feature](../../test/features/lebenszyklus.feature)

1. `@LIFE-001` *Freigegebenes Buch vor dem Erscheinungsdatum ist für Kunden unsichtbar*: **Given** das Buch "Nachtfrost" hat den Status "Freigegeben" mit einem Erscheinungsdatum in der Zukunft, **When** der Kunde "karl" den Katalog durchsucht, **Then** ist "Nachtfrost" nicht in den Ergebnissen enthalten

2. `@LIFE-002` *Freigegebenes Buch wird am Erscheinungsdatum veröffentlicht*: **Given** das Buch "Nachtfrost" hat den Status "Freigegeben" mit dem Erscheinungsdatum "2027-03-01", **When** der "2027-03-01" um 00:00 Uhr deutscher Zeit erreicht ist, **Then** hat das Buch spätestens 15 Minuten danach den Status "Veröffentlicht", **And** die Statushistorie enthält einen Eintrag "Freigegeben → Veröffentlicht" mit Person "System"

3. `@LIFE-003` *Freigabe eines Buches mit erreichtem Erscheinungsdatum veröffentlicht es sofort*: **Given** das Buch "Sturmzeit" hat den Status "In Prüfung" mit einem Erscheinungsdatum in der Vergangenheit, **When** "clara" das Buch "Sturmzeit" freigibt, **Then** hat das Buch den Status "Veröffentlicht", **And** die Statushistorie enthält die Einträge "In Prüfung → Freigegeben" durch "clara" und "Freigegeben → Veröffentlicht" durch "System"

4. `@LIFE-004` *Bibliografische Daten veröffentlichter Bücher sind gesperrt*: **Given** das Buch "Nachtfrost" hat den Status "Veröffentlicht", **When** "`<benutzer>`" das Feld "`<feld>`" von "Nachtfrost" ändert, **Then** wird die Änderung mit dem Hinweis "Bibliografische Daten veröffentlichter Bücher sind gesperrt" abgelehnt

   Examples:

   | benutzer | feld |
   | --- | --- |
   | alice | Titel |
   | erik | ISBN |
   | frida | Erscheinungsdatum |

5. `@LIFE-005` *Statushistorie zeigt alle Statuswechsel chronologisch*: **Given** "Nachtfrost" wurde eingereicht, zurückgewiesen, erneut eingereicht und freigegeben, **When** ein berechtigter Benutzer die Detailansicht von "Nachtfrost" öffnet, **Then** zeigt die Statushistorie vier Einträge in zeitlicher Reihenfolge mit Zeitpunkt, Person und ggf. Kommentar

6. `@LIFE-006` *Administrator archiviert ein veröffentlichtes Buch*: **Given** das Buch "Nachtfrost" hat den Status "Veröffentlicht", **When** "frida" das Buch "Nachtfrost" archiviert, **Then** hat das Buch den Status "Archiviert", **And** die Statushistorie enthält einen Eintrag "Veröffentlicht → Archiviert" mit Person "frida", **And** "Nachtfrost" ist für Kunden nicht mehr sichtbar

7. `@LIFE-007` *Nur veröffentlichte Bücher können archiviert werden*: **Given** das Buch "Sturmzeit" hat den Status "Entwurf", **When** "frida" das Buch "Sturmzeit" archiviert, **Then** wird das Archivieren mit dem Hinweis "Aktion im aktuellen Status nicht erlaubt" abgelehnt

8. `@LIFE-008` *Archivierte Bücher sind unveränderlich*: **Given** das Buch "Nachtfrost" hat den Status "Archiviert", **When** "erik" den Preis von "Nachtfrost" ändert, **Then** wird die Änderung mit dem Hinweis "Archivierte Bücher können nicht geändert werden" abgelehnt

9. `@LIFE-009` *Bücher können nicht gelöscht werden*: **Given** das Buch "Sturmzeit" hat den Status "`<status>`", **When** "`<benutzer>`" das Buch "Sturmzeit" löscht, **Then** wird das Löschen mit dem Hinweis "Bücher können nicht gelöscht werden" abgelehnt, **And** das Buch "Sturmzeit" ist unverändert vorhanden

   Examples:

   | benutzer | status |
   | --- | --- |
   | alice | Entwurf |
   | frida | Veröffentlicht |

---

### User Story 4 - Kunde sucht und bestellt Bücher (Priority: P2)

Ein Kunde sieht ausschließlich veröffentlichte Bücher, sucht per Freitext, filtert nach Genre (inkl.
Untergenres), Autor, Sprache, Preisspanne und Format und bestellt Bücher. Eine Bestellung reduziert
den Lagerbestand; bei unzureichendem Bestand wird sie abgelehnt.

**Why this priority**: Liefert den eigentlichen Geschäftsnutzen, setzt aber veröffentlichte Bücher
(US 1–3) voraus.

**Independent Test**: Mit „karl“ nach Genre filtern, ein Buch bestellen und den reduzierten Bestand
prüfen; eine Bestellung über dem Bestand wird abgelehnt.

**Acceptance Scenarios**:

Gherkin: [katalog-und-bestellung.feature](../../test/features/katalog-und-bestellung.feature)

*Background*: **Given** der Kunde "karl" ist angemeldet, **And** der Katalog enthält Bücher in den Status "Entwurf", "In Prüfung", "Freigegeben", "Veröffentlicht" und "Archiviert"

1. `@SHOP-001` *Kunde sieht nur veröffentlichte Bücher*: **When** "karl" den Katalog öffnet, **Then** enthält die Liste ausschließlich Bücher mit dem Status "Veröffentlicht"

2. `@SHOP-002` *Direkter Zugriff auf ein nicht veröffentlichtes Buch wird verweigert*: **Given** das Buch "Sturmzeit" hat den Status "Entwurf", **When** "karl" die Detailansicht von "Sturmzeit" direkt aufruft, **Then** erhält "karl" den Hinweis "Buch nicht gefunden"

3. `@SHOP-003` *Filter nach Genre schließt Untergenres ein*: **Given** das veröffentlichte Buch "Nachtfrost" gehört zum Genre "Belletristik > Krimi > Skandinavien", **When** "karl" nach dem Genre "Belletristik > Krimi" filtert, **Then** ist "Nachtfrost" in den Ergebnissen enthalten

4. `@SHOP-004` *Kunde filtert den Katalog*: **When** "karl" nach `<kriterium>` "`<wert>`" filtert, **Then** enthalten die Ergebnisse nur veröffentlichte Bücher, die dem Kriterium `<kriterium>` "`<wert>`" entsprechen

   Examples:

   | kriterium | wert |
   | --- | --- |
   | Autor | Lena Berg |
   | Sprache | Deutsch |
   | Format | E-Book |
   | Preisspanne | 10,00–20,00 € |

5. `@SHOP-005` *Kunde sucht per Freitext*: **When** "karl" nach "Fjord" sucht, **Then** enthalten die Ergebnisse alle veröffentlichten Bücher, deren Titel, Untertitel, Autorname, ISBN oder Schlagworte "Fjord" enthalten

6. `@SHOP-006` *Bestellung bei ausreichendem Bestand reduziert den Lagerbestand*: **Given** das veröffentlichte Buch "Nachtfrost" hat einen Lagerbestand von 10, **When** "karl" 3 Exemplare von "Nachtfrost" bestellt, **Then** wird die Bestellung bestätigt, **And** der Lagerbestand von "Nachtfrost" beträgt 7

7. `@SHOP-007` *Bestellung bei unzureichendem Bestand wird abgelehnt*: **Given** das veröffentlichte Buch "Nachtfrost" hat einen Lagerbestand von 2, **When** "karl" 3 Exemplare von "Nachtfrost" bestellt, **Then** wird die Bestellung mit dem Hinweis "Nicht genügend Bestand" abgelehnt, **And** der Lagerbestand von "Nachtfrost" beträgt 2

8. `@SHOP-008` *Bestellmenge muss mindestens 1 sein*: **When** "karl" 0 Exemplare von "Nachtfrost" bestellt, **Then** wird die Bestellung mit dem Hinweis "Menge muss mindestens 1 sein" abgelehnt

9. `@SHOP-009` *Gleichzeitige Bestellungen des letzten Exemplars*: **Given** das veröffentlichte Buch "Nachtfrost" hat einen Lagerbestand von 1, **When** "karl" und ein weiterer Kunde gleichzeitig je 1 Exemplar von "Nachtfrost" bestellen, **Then** wird genau eine Bestellung bestätigt, **And** der Lagerbestand von "Nachtfrost" beträgt 0

---

### User Story 5 - Vertrieb pflegt Preise und Bestand und sieht Bestellungen (Priority: P2)

Der Vertrieb pflegt Preis und Lagerbestand veröffentlichter Bücher und sieht alle Bestellungen,
sowohl gesamt als auch je Buch in der Detailansicht.

**Why this priority**: Notwendig für einen laufenden Verkauf, aber nicht für den redaktionellen
Kernprozess.

**Independent Test**: Mit „erik“ Preis und Bestand eines veröffentlichten Buches ändern und die
Bestellungen von „karl“ einsehen.

**Acceptance Scenarios**:

Gherkin: [vertrieb.feature](../../test/features/vertrieb.feature)

*Background*: **Given** "erik" hat die Rolle "Vertrieb", **And** das Buch "Nachtfrost" hat den Status "Veröffentlicht" und den Preis 18,00 EUR

1. `@SALES-001` *Vertrieb ändert den Preis eines veröffentlichten Buches*: **When** "erik" den Preis von "Nachtfrost" auf 16,00 EUR ändert, **Then** sehen Kunden für "Nachtfrost" den Preis 16,00 EUR

2. `@SALES-002` *Bestehende Bestellungen behalten ihren Preis*: **Given** "karl" hat "Nachtfrost" zum Preis von 18,00 EUR bestellt, **When** "erik" den Preis von "Nachtfrost" auf 16,00 EUR ändert, **Then** weist die Bestellung von "karl" weiterhin 18,00 EUR aus

3. `@SALES-003` *Vertrieb ändert den Lagerbestand*: **When** "erik" den Lagerbestand von "Nachtfrost" auf 25 setzt, **Then** beträgt der Lagerbestand von "Nachtfrost" 25

4. `@SALES-004` *Ungültige Preise und Bestände werden abgelehnt*: **When** "erik" für "Nachtfrost" das Feld "`<feld>`" auf "`<wert>`" setzt, **Then** wird die Änderung mit dem Hinweis "`<hinweis>`" abgelehnt

   Examples:

   | feld | wert | hinweis |
   | --- | --- | --- |
   | Preis | 0 | Preis muss größer als 0 sein |
   | Lagerbestand | -1 | Lagerbestand darf nicht negativ sein |

5. `@SALES-005` *Vertrieb pflegt keine Preise nicht veröffentlichter Bücher*: **Given** das Buch "Sturmzeit" hat den Status "In Prüfung", **When** "erik" den Preis von "Sturmzeit" ändert, **Then** wird die Änderung mit dem Hinweis "Buch nicht gefunden" abgelehnt

6. `@SALES-006` *Vertrieb sieht alle Bestellungen*: **Given** es existieren Bestellungen mehrerer Kunden, **When** "erik" die Bestellübersicht öffnet, **Then** sieht "erik" alle Bestellungen mit Buch, Menge, Preis, Kunde und Zeitpunkt

7. `@SALES-007` *Vertrieb sieht die Bestellungen eines Buches in der Detailansicht*: **Given** "karl" hat 2 Exemplare von "Nachtfrost" bestellt, **When** "erik" die Detailansicht von "Nachtfrost" öffnet, **Then** enthält der Abschnitt "Bestellungen" die Bestellung von "karl" über 2 Exemplare

---

### User Story 6 - Rollenspezifische Arbeitslisten und Detailansicht (Priority: P2)

Jede Rolle startet in einer sinnvoll vorgefilterten Liste. Status sind farblich hervorgehoben,
niedriger Lagerbestand ist markiert. Die Detailansicht gliedert Metadaten, Autoren, Statushistorie
und (für den Vertrieb) Bestellungen. Aktionen erscheinen nur, wenn Rolle und Status sie erlauben.

**Why this priority**: Macht die Anwendung effizient bedienbar und die Vorführung in unter
5 Minuten möglich.

**Independent Test**: Nacheinander mit jedem Demo-Benutzer anmelden und Startliste sowie angebotene
Aktionen prüfen.

**Acceptance Scenarios**:

Gherkin: [arbeitslisten.feature](../../test/features/arbeitslisten.feature)

1. `@LIST-001` *Startliste mit rollenspezifischem Standardfilter*: **When** ein Benutzer mit der Rolle "`<rolle>`" die Anwendung öffnet, **Then** sieht er die Liste "`<startliste>`"

   Examples:

   | rolle | startliste |
   | --- | --- |
   | Kunde | Veröffentlichte Bücher |
   | Redakteur | Meine Entwürfe und zurückgewiesenen Bücher |
   | Lektor | Bücher in Prüfung |
   | Vertrieb | Veröffentlichte Bücher mit Bestand |
   | Administrator | Alle Bücher |

2. `@LIST-002` *Zurückgewiesene Bücher sind in der Redakteursliste gekennzeichnet*: **Given** "clara" hat den Entwurf "Nachtfrost" von "alice" zurückgewiesen, **When** "alice" ihre Startliste öffnet, **Then** ist "Nachtfrost" als "zurückgewiesen" gekennzeichnet

3. `@LIST-003` *Status wird farblich hervorgehoben*: **When** ein Administrator die Liste "Alle Bücher" öffnet, **Then** wird jeder der fünf Status in einer eigenen, unterscheidbaren Farbe dargestellt

4. `@LIST-004` *Bücher mit niedrigem Lagerbestand werden markiert*: **Given** das veröffentlichte Buch "Nachtfrost" hat einen Lagerbestand von `<bestand>`, **When** "erik" die Liste der veröffentlichten Bücher öffnet, **Then** ist "Nachtfrost" `<markierung>`

   Examples:

   | bestand | markierung |
   | --- | --- |
   | 5 | als "niedriger Bestand" markiert |
   | 6 | nicht als "niedriger Bestand" markiert |

5. `@LIST-005` *Detailansicht ist gegliedert*: **When** "alice" die Detailansicht eines Buches in ihrem Genre öffnet, **Then** sieht sie die Abschnitte "Metadaten", "Autoren" und "Statushistorie", **And** der Abschnitt "Bestellungen" wird nicht angezeigt

6. `@LIST-006` *Aktionen werden nur angeboten, wenn Rolle und Status es erlauben*: **Given** ein Buch im Genre "Belletristik" hat den Status "`<status>`", **When** "`<benutzer>`" die Detailansicht des Buches öffnet, **Then** wird die Aktion "`<aktion>`" `<sichtbarkeit>`

   Examples:

   | benutzer | status | aktion | sichtbarkeit |
   | --- | --- | --- | --- |
   | alice | Entwurf | Einreichen | angeboten |
   | alice | In Prüfung | Einreichen | nicht angeboten |
   | clara | In Prüfung | Freigeben | angeboten |
   | clara | In Prüfung | Zurückweisen | angeboten |
   | frida | Veröffentlicht | Archivieren | angeboten |
   | frida | Freigegeben | Archivieren | nicht angeboten |
   | karl | Veröffentlicht | Bestellen | angeboten |
   | erik | Veröffentlicht | Bestellen | nicht angeboten |

7. `@LIST-007` *Freigeben wird bei Verstoß gegen das Vier-Augen-Prinzip nicht angeboten*: **Given** "david" hat das Buch "Fjordlicht" zur Prüfung eingereicht, **When** "david" die Detailansicht von "Fjordlicht" öffnet, **Then** wird die Aktion "Freigeben" nicht angeboten

---

### User Story 7 - Serverseitige Durchsetzung der Berechtigungen (Priority: P1)

Rollen- und Statusregeln gelten nicht nur in der Oberfläche, sondern auch bei direktem Aufruf
unter Umgehung der Oberfläche. Unerlaubte Aufrufe werden abgelehnt und verändern nichts.

**Why this priority**: Explizites Erfolgskriterium; ohne Durchsetzung wären Freigabeprozess und
Vier-Augen-Prinzip wirkungslos.

**Independent Test**: Für jede Kombination aus Rolle, Status und unerlaubter Aktion einen direkten
Aufruf absetzen und prüfen, dass er abgelehnt wird und das Buch unverändert bleibt.

**Acceptance Scenarios**:

Gherkin: [berechtigungen.feature](../../test/features/berechtigungen.feature)

1. `@AUTH-001` *Unerlaubte direkte Aufrufe werden abgelehnt und ändern nichts*: **Given** das Buch "Nachtfrost" hat den Status "`<status>`", **When** "`<benutzer>`" die Aktion "`<aktion>`" für "Nachtfrost" direkt aufruft, **Then** wird der Aufruf abgelehnt, **And** Status, Daten und Statushistorie von "Nachtfrost" bleiben unverändert

   Examples:

   | benutzer | status | aktion |
   | --- | --- | --- |
   | karl | Entwurf | Einreichen |
   | karl | Entwurf | Bestellen |
   | alice | In Prüfung | Freigeben |
   | bob | Entwurf | Einreichen |
   | clara | Entwurf | Titel ändern |
   | erik | Veröffentlicht | Archivieren |
   | alice | Veröffentlicht | Archivieren |
   | frida | In Prüfung | Archivieren |

2. `@AUTH-002` *Nicht angemeldete Benutzer haben keinen Zugriff*: **When** ein nicht angemeldeter Benutzer die Bücherliste aufruft, **Then** wird er zur Anmeldung aufgefordert

3. `@AUTH-003` *Ein Benutzer mit mehreren Rollen hat die Rechte aller seiner Rollen*: **Given** "david" hat die Rollen "Redakteur" und "Lektor", **And** das Buch "Nachtfrost" wurde von "alice" zur Prüfung eingereicht, **When** "david" das Buch "Nachtfrost" freigibt, **Then** hat das Buch den Status "Freigegeben"

4. `@AUTH-004` *Redakteur sieht keine Bücher außerhalb seiner Genres*: **Given** das Buch "Die Hanse" gehört zum Genre "Sachbuch > Geschichte" und hat den Status "Entwurf", **When** "alice" die Detailansicht von "Die Hanse" direkt aufruft, **Then** erhält "alice" den Hinweis "Buch nicht gefunden"

5. `@AUTH-005` *Jede Rolle sieht nur Bücher in den für ihre Aufgabe nötigen Status*: **Given** ein Buch im Genre "Belletristik" hat den Status "`<status>`", **When** "`<benutzer>`" die Bücherliste aufruft, **Then** ist das Buch für "`<benutzer>`" `<sichtbarkeit>`

   Examples:

   | benutzer | status | sichtbarkeit |
   | --- | --- | --- |
   | alice | Entwurf | sichtbar |
   | alice | Archiviert | sichtbar |
   | clara | In Prüfung | sichtbar |
   | clara | Entwurf | nicht sichtbar |
   | clara | Freigegeben | nicht sichtbar |
   | clara | Veröffentlicht | nicht sichtbar |
   | erik | Veröffentlicht | sichtbar |
   | erik | Archiviert | sichtbar |
   | erik | Entwurf | nicht sichtbar |
   | erik | Freigegeben | nicht sichtbar |
   | frida | Entwurf | sichtbar |
   | frida | Freigegeben | sichtbar |

---

### User Story 8 - Administrator pflegt Stammdaten und Genre-Zuordnungen (Priority: P3)

Der Administrator pflegt Genres (hierarchisch), Verlage und Sprachen und ordnet Redakteure Genres
zu. Verwendete Stammdaten können nicht gelöscht werden.

**Why this priority**: Stammdaten sind für die Demo über Beispieldaten vorbefüllt; die Pflege wird
erst im laufenden Betrieb wichtig.

**Independent Test**: Mit „frida“ ein Untergenre anlegen und „bob“ zuordnen; „bob“ kann danach
Bücher in diesem Genre bearbeiten.

**Acceptance Scenarios**:

Gherkin: [administration.feature](../../test/features/administration.feature)

*Background*: **Given** "frida" hat die Rolle "Administrator"

1. `@ADMIN-001` *Administrator legt ein Untergenre an*: **Given** das Genre "Belletristik > Krimi" existiert, **When** "frida" das Untergenre "Skandinavien" unter "Belletristik > Krimi" anlegt, **Then** ist das Genre "Belletristik > Krimi > Skandinavien" für Bücher auswählbar

2. `@ADMIN-002` *Verwendetes Genre kann nicht gelöscht werden*: **Given** dem Genre "Belletristik > Krimi > Skandinavien" ist mindestens ein Buch zugeordnet, **When** "frida" das Genre "Belletristik > Krimi > Skandinavien" löscht, **Then** wird das Löschen mit dem Hinweis "Genre wird noch verwendet" abgelehnt

3. `@ADMIN-003` *Administrator pflegt Verlage und Sprachen*: **When** "frida" `<stammdatum>` "`<wert>`" anlegt, **Then** ist "`<wert>`" bei der Erfassung von Büchern auswählbar

   Examples:

   | stammdatum | wert |
   | --- | --- |
   | den Verlag | Nordlicht Verlag |
   | die Sprache | Schwedisch |

4. `@ADMIN-004` *Administrator ordnet einem Redakteur ein Genre zu*: **Given** "bob" ist nur dem Genre "Sachbuch" zugeordnet, **When** "frida" "bob" zusätzlich dem Genre "Belletristik > Krimi" zuordnet, **Then** darf "bob" Entwürfe im Genre "Belletristik > Krimi > Skandinavien" bearbeiten

5. `@ADMIN-005` *Entzug einer Genre-Zuordnung entzieht die Bearbeitungsberechtigung*: **Given** "bob" ist den Genres "Sachbuch" und "Belletristik > Krimi" zugeordnet, **When** "frida" die Zuordnung von "bob" zu "Belletristik > Krimi" entfernt, **Then** darf "bob" keine Entwürfe im Genre "Belletristik > Krimi" mehr bearbeiten

6. `@ADMIN-006` *Nur Administratoren pflegen Stammdaten*: **When** "alice" das Genre "Belletristik > Fantasy" anlegt, **Then** wird das Anlegen mit dem Hinweis "Keine Berechtigung" abgelehnt

7. `@ADMIN-007` *Einem Buch zugeordneter Autor kann nicht gelöscht werden*: **Given** der Autor "Lena Berg" ist dem Buch "Nachtfrost" zugeordnet, **When** "alice" den Autor "Lena Berg" löscht, **Then** wird das Löschen mit dem Hinweis "Autor ist Büchern zugeordnet" abgelehnt

---

### User Story 9 - Demo-Benutzer und Beispieldaten (Priority: P2)

Für Vorführungen gibt es feste Testbenutzer (mindestens einer je Rolle, zwei Redakteure mit
unterschiedlichen Genres, ein Benutzer mit Redakteur- und Lektor-Rolle) sowie realistische
Beispieldaten in allen Status.

**Why this priority**: Voraussetzung für die Vorführbarkeit und das Erfolgskriterium „Durchlauf in
unter 5 Minuten“.

**Independent Test**: Anwendung mit Beispieldaten starten und den vollständigen Durchlauf mit den
Demo-Benutzern durchspielen.

**Acceptance Scenarios**:

Gherkin: [demo.feature](../../test/features/demo.feature)

1. `@DEMO-001` *Demo-Benutzer sind mit ihren Rollen verfügbar*: **When** die Anwendung mit Beispieldaten gestartet wird, **Then** stehen folgende Demo-Benutzer zur Verfügung:

   | benutzer | rollen | genres |
   | --- | --- | --- |
   | alice | Redakteur | Belletristik |
   | bob | Redakteur | Sachbuch |
   | clara | Lektor |  |
   | david | Redakteur, Lektor | Belletristik |
   | erik | Vertrieb |  |
   | frida | Administrator |  |
   | karl | Kunde |  |


2. `@DEMO-002` *Beispieldaten haben realistischen Umfang*: **When** die Anwendung mit Beispieldaten gestartet wird, **Then** enthält der Katalog mindestens 30 Bücher und mindestens 15 Autoren, **And** die Genre-Hierarchie hat mindestens drei Ebenen, **And** jeder der fünf Status ist mit mindestens einem Buch vertreten

3. `@DEMO-003` *Beispieldaten decken die Sonderfälle der Vorführung ab*: **When** die Anwendung mit Beispieldaten gestartet wird, **Then** gibt es mindestens ein Buch mit mehreren Autoren, **And** mindestens ein freigegebenes Buch mit Erscheinungsdatum in der Zukunft, **And** mindestens ein zurückgewiesenes Buch mit Begründung, **And** mindestens ein veröffentlichtes Buch mit niedrigem Lagerbestand, **And** mindestens ein von "david" eingereichtes Buch in Prüfung

4. `@DEMO-004` *Vollständiger Durchlauf mit den Demo-Benutzern*: **Given** das Erscheinungsdatum des neuen Buches liegt in der Vergangenheit, **When** "alice" ein Buch anlegt und zur Prüfung einreicht, **And** "clara" das Buch mit Begründung zurückweist, **And** "alice" das Buch korrigiert und erneut einreicht, **And** "clara" das Buch freigibt, **And** "karl" ein Exemplar des Buches bestellt, **Then** ist die Bestellung bestätigt und der Lagerbestand um 1 reduziert, **And** die Statushistorie des Buches zeigt alle Statuswechsel

---

### Edge Cases

- Zwei Kunden bestellen gleichzeitig das letzte Exemplar → genau eine Bestellung gelingt, der
  Bestand wird nie negativ (`@SHOP-009`).
- Ein Benutzer mit den Rollen Redakteur und Lektor versucht, sein eigenes Buch freizugeben → wird
  abgelehnt und die Aktion nicht angeboten (`@REVIEW-006`, `@REVIEW-007`, `@LIST-007`).
- Freigabe eines Buches, dessen Erscheinungsdatum bereits erreicht ist → sofort veröffentlicht
  (`@LIFE-003`).
- ISBN mit Bindestrichen bzw. Leerzeichen wird normalisiert; falsche Prüfziffer, falsche Länge oder
  Dublette werden abgelehnt (`@EDIT-002`, `@EDIT-003`).
- Redakteur ruft ein Buch außerhalb seiner Genres direkt auf → „Buch nicht gefunden“ (`@AUTH-004`).
- Entzug einer Genre-Zuordnung wirkt sofort (`@ADMIN-005`).
- Löschen verwendeter Genres oder zugeordneter Autoren wird verhindert (`@ADMIN-002`, `@ADMIN-007`).
- Preisänderungen wirken nicht auf bestehende Bestellungen (`@SALES-002`).
- Archivierte Bücher sind weder änderbar noch bestellbar (`@LIFE-008`, `@AUTH-001`).
- Löschen eines Buches – auch eines nie eingereichten Entwurfs – wird abgelehnt (`@LIFE-009`).
- Zwei Redakteure wollen denselben Entwurf gleichzeitig bearbeiten → der Zweite wird mit Hinweis
  auf den bearbeitenden Benutzer abgewiesen; keine Änderung geht verloren (`@EDIT-013`).

## Requirements *(mandatory)*

### Functional Requirements

**Bücher und Metadaten**

- **FR-001**: System MUST Bücher mit folgenden Metadaten verwalten: ISBN-13, Titel, Untertitel,
  geordnete Liste von Autoren, Verlag, Genre, Sprache, Erscheinungsdatum, Seitenzahl, Format
  (Hardcover, Taschenbuch, E-Book), Preis mit Währung, Lagerbestand, Klappentext, Schlagworte.
- **FR-002**: System MUST die ISBN-13 auf 13 Ziffern und gültige Prüfziffer prüfen und
  systemweit eindeutig halten; Bindestriche und Leerzeichen werden bei der Eingabe ignoriert
  (`@EDIT-002`, `@EDIT-003`).
- **FR-003**: Pflichtmetadaten für das Einreichen sind: ISBN-13, Titel, mindestens ein Autor,
  Verlag, Genre, Sprache, Erscheinungsdatum, Seitenzahl (> 0, außer bei E-Books), Format, Preis
  (> 0) mit Währung und Klappentext. Untertitel, Schlagworte und Lagerbestand (Standard 0) sind
  optional (`@EDIT-007`, `@EDIT-008`).
- **FR-004**: System MUST die Reihenfolge der Autoren eines Buches speichern und überall in dieser
  Reihenfolge anzeigen (`@EDIT-004`).
- **FR-005**: System MUST Autoren als eigenständige Stammdaten führen (Name, Geburtsdatum,
  optional Sterbedatum, Nationalität, Kurzbiografie), die mehreren Büchern zugeordnet werden
  können; Sterbedatum darf nicht vor dem Geburtsdatum liegen; zugeordnete Autoren können nicht
  gelöscht werden (`@EDIT-005`, `@EDIT-006`, `@ADMIN-007`).
- **FR-006**: Genres MUST hierarchisch mit beliebig vielen Ebenen gepflegt werden können
  (`@ADMIN-001`).

**Lebenszyklus**

- **FR-010**: System MUST ausschließlich die Statusübergänge Entwurf → In Prüfung (Einreichen),
  In Prüfung → Freigegeben (Freigeben), In Prüfung → Entwurf (Zurückweisen),
  Freigegeben → Veröffentlicht (automatisch) und Veröffentlicht → Archiviert (Archivieren)
  zulassen (`@REVIEW-010`, `@LIFE-007`). Bücher können in keinem Status und von keiner Rolle
  gelöscht werden; aus dem Katalog verschwinden sie nur durch Archivieren (`@LIFE-009`).
- **FR-011**: Einreichen MUST nur möglich sein, wenn alle Pflichtmetadaten vollständig und gültig
  sind; fehlende bzw. ungültige Felder werden benannt (`@EDIT-008`).
- **FR-012**: Zurückweisen MUST eine Begründung erfordern, die dem Redakteur am Buch angezeigt
  wird (`@REVIEW-003`–`@REVIEW-005`).
- **FR-013**: System MUST das Vier-Augen-Prinzip durchsetzen: Wer ein Buch eingereicht oder als
  Letzter bearbeitet hat, darf es nicht freigeben (`@REVIEW-006`–`@REVIEW-008`).
- **FR-014**: Ein freigegebenes Buch MUST am Erscheinungsdatum ab 00:00 Uhr deutscher Zeit
  (Europe/Berlin), spätestens 15 Minuten danach, automatisch in „Veröffentlicht“ wechseln; ist das
  Datum bei Freigabe bereits erreicht, wechselt es sofort (`@LIFE-002`,
  `@LIFE-003`).
- **FR-015**: Nur Entwürfe sind bibliografisch bearbeitbar. Bei veröffentlichten Büchern sind
  ausschließlich Preis und Lagerbestand änderbar; archivierte Bücher sind unveränderlich
  (`@EDIT-012`, `@LIFE-004`, `@LIFE-008`). Ein Entwurf, dessen Bearbeitung ein Benutzer begonnen
  hat, ist bis zum Speichern oder Verwerfen für andere Benutzer zur Bearbeitung gesperrt; der
  Hinweis nennt den bearbeitenden Benutzer (`@EDIT-013`).
- **FR-016**: System MUST jeden Statuswechsel mit Zeitpunkt, auslösender Person (bzw. „System“)
  und ggf. Kommentar protokollieren und als chronologische Historie am Buch anzeigen
  (`@LIFE-005`).

**Rollen und Berechtigungen**

- **FR-020**: Kunden MUST ausschließlich veröffentlichte Bücher sehen, per Freitext suchen und nach
  Genre (inkl. Untergenres), Autor, Sprache, Preisspanne und Format filtern können
  (`@SHOP-001`–`@SHOP-005`).
- **FR-021**: Kunden MUST veröffentlichte Bücher in einer Menge ≥ 1 bestellen können; die
  Bestellung reduziert den Lagerbestand – auch bei gleichzeitigen Bestellungen korrekt – und wird bei unzureichendem Bestand abgelehnt; der
  Bestand wird nie negativ (`@SHOP-006`–`@SHOP-009`).
- **FR-022**: Eine Bestellung MUST Buch, Menge, Preis und Währung zum Bestellzeitpunkt, Kunde und
  Zeitpunkt festhalten (`@SALES-002`, `@SALES-006`).
- **FR-023**: Redakteure MUST Bücher und Autoren anlegen, Entwürfe bearbeiten und einreichen
  können – Bücher nur in den ihnen zugeordneten Genres einschließlich aller Untergenres; Bücher
  außerhalb ihrer Genres sind für sie nicht sichtbar (`@EDIT-009`–`@EDIT-011`, `@AUTH-004`).
- **FR-024**: Lektoren MUST alle Bücher im Status „In Prüfung“ genreübergreifend sehen und
  freigeben oder zurückweisen können; sie bearbeiten keine Metadaten (`@REVIEW-001`,
  `@REVIEW-009`).
- **FR-025**: Der Vertrieb MUST Preise und Lagerbestand veröffentlichter Bücher pflegen und alle
  Bestellungen sehen; Preis > 0, Bestand ≥ 0 (`@SALES-001`–`@SALES-007`).
- **FR-026**: Administratoren MUST Genres, Verlage und Sprachen pflegen, Redakteure Genres
  zuordnen und veröffentlichte Bücher archivieren können; verwendete Stammdaten können nicht
  gelöscht werden (`@ADMIN-001`–`@ADMIN-006`, `@LIFE-006`).
- **FR-027**: Ein Benutzer MUST mehrere Rollen besitzen können und erhält die Vereinigung ihrer
  Rechte, eingeschränkt durch das Vier-Augen-Prinzip (`@AUTH-003`).
- **FR-028**: System MUST alle Rollen- und Statusregeln serverseitig durchsetzen; unerlaubte
  Aufrufe – auch direkt unter Umgehung der Oberfläche – werden abgelehnt und verändern weder Daten
  noch Historie (`@AUTH-001`).
- **FR-028a**: Lesende Sichtbarkeit nach Rolle und Status: Kunde nur „Veröffentlicht“; Redakteur
  alle Status in seinen Genres; Lektor nur „In Prüfung“; Vertrieb „Veröffentlicht“ und
  „Archiviert“; Administrator alle. Bei mehreren Rollen gilt die Vereinigung. Nicht sichtbare
  Bücher werden bei Direktaufruf wie nicht vorhanden behandelt („Buch nicht gefunden“)
  (`@AUTH-004`, `@AUTH-005`, `@SALES-005`).
- **FR-029**: Nur angemeldete Benutzer haben Zugriff auf die Anwendung (`@AUTH-002`).

**Übersicht und Arbeitslisten**

- **FR-030**: Jede Rolle MUST in einer Liste mit Standardfilter starten: Kunde „Veröffentlichte
  Bücher“, Redakteur „Meine Entwürfe und zurückgewiesenen Bücher“, Lektor „Bücher in Prüfung“,
  Vertrieb „Veröffentlichte Bücher mit Bestand“, Administrator „Alle Bücher“ (`@LIST-001`).
  „Meine“ bezeichnet Entwürfe, die der Redakteur angelegt oder zuletzt bearbeitet hat.
- **FR-031**: Der Status MUST in Listen und Detailansicht farblich unterscheidbar dargestellt
  werden; zurückgewiesene Entwürfe sind gekennzeichnet (`@LIST-002`, `@LIST-003`).
- **FR-032**: Bücher mit einem Lagerbestand ≤ 5 MUST als „niedriger Bestand“ markiert werden
  (`@LIST-004`).
- **FR-033**: Die Detailansicht MUST in die Abschnitte Metadaten, Autoren, Statushistorie und –
  nur für den Vertrieb – Bestellungen gegliedert sein (`@LIST-005`, `@SALES-007`).
- **FR-034**: Aktionen (Einreichen, Freigeben, Zurückweisen, Archivieren, Bestellen) MUST nur
  angeboten werden, wenn Rolle, Status und Vier-Augen-Prinzip sie erlauben (`@LIST-006`,
  `@LIST-007`).

**Demo und Beispieldaten**

- **FR-040**: System MUST feste Demo-Benutzer bereitstellen: alice (Redakteur, Belletristik), bob
  (Redakteur, Sachbuch), clara (Lektor), david (Redakteur + Lektor, Belletristik), erik
  (Vertrieb), frida (Administrator), karl (Kunde) (`@DEMO-001`).
- **FR-041**: System MUST Beispieldaten mit mindestens 30 Büchern, 15 Autoren, einer
  Genre-Hierarchie mit mindestens drei Ebenen und Büchern in allen fünf Status bereitstellen,
  einschließlich der für die Vorführung nötigen Sonderfälle (`@DEMO-002`, `@DEMO-003`).

### Key Entities *(include if feature involves data)*

- **Buch**: Katalogeintrag mit bibliografischen Daten (ISBN-13, Titel, Untertitel, Erscheinungsdatum,
  Seitenzahl, Format, Klappentext, Schlagworte), kaufmännischen Daten (Preis, Währung,
  Lagerbestand), Status, angelegt von / zuletzt bearbeitet von / eingereicht von. Gehört zu genau
  einem Genre, einem Verlag und einer Sprache.
- **Autor**: Stammdatum mit Name, Geburtsdatum, optionalem Sterbedatum, Nationalität und
  Kurzbiografie; kann vielen Büchern zugeordnet sein.
- **Buch-Autor-Zuordnung**: Verknüpft Buch und Autor mit einer Position (1 = Hauptautor).
- **Genre**: Hierarchischer Katalogbegriff mit optionalem übergeordnetem Genre
  (z. B. Belletristik > Krimi > Skandinavien).
- **Verlag**, **Sprache**: Vom Administrator gepflegte Stammdaten. **Währung**: feste
  Werteliste (ISO 4217), nicht über die Anwendung pflegbar.
- **Statushistorie-Eintrag**: Buch, Ausgangs- und Zielstatus, Zeitpunkt, Person (oder „System“),
  optionaler Kommentar (bei Zurückweisung Pflicht).
- **Bestellung**: Buch, Kunde, Menge, Preis und Währung zum Bestellzeitpunkt, Zeitpunkt.
- **Benutzer**: Demo-Benutzer mit einer oder mehreren Rollen (Kunde, Redakteur, Lektor, Vertrieb,
  Administrator).
- **Redakteur-Genre-Zuordnung**: Legt fest, in welchen Genres (inkl. Untergenres) ein Redakteur
  Bücher bearbeiten darf.

## Success Criteria *(mandatory)*

### Measurable Outcomes

- **SC-001**: 100 % der unerlaubten Aktionen (laut Rollen-/Status-Matrix) werden abgelehnt – über
  die Oberfläche wie auch bei direktem Aufruf – ohne Daten oder Historie zu verändern.
- **SC-002**: Der vollständige Durchlauf Anlegen → Einreichen → Zurückweisen → Korrigieren →
  Freigeben → Bestellen ist mit den Demo-Benutzern in unter 5 Minuten vorführbar.
- **SC-003**: Die Beispieldaten umfassen mindestens 30 Bücher, 15 Autoren, 3 Genre-Ebenen und
  mindestens ein Buch je Status.
- **SC-004**: Jeder Demo-Benutzer findet seine nächste Aufgabe in seiner Startliste, ohne einen
  Filter manuell setzen zu müssen.
- **SC-005**: Ein Kunde findet ein bestimmtes veröffentlichtes Buch über Suche oder Filter mit
  höchstens drei Interaktionen.
- **SC-006**: Für 100 % der Statuswechsel ist in der Historie nachvollziehbar, wer wann welchen
  Wechsel ausgelöst hat.
- **SC-007**: Behaviour-Coverage von 100 %: Jedes der in diesem Dokument referenzierten
  Gherkin-Szenarien ist durch einen automatisierten, grünen Test nachgewiesen.

## Assumptions

- Die Anmeldung erfolgt mit den festen Demo-Benutzern; Selbstregistrierung, Passwortverwaltung und
  produktives Identity-Management sind nicht Teil dieses Features.
- Der Übergang Freigegeben → Veröffentlicht erfolgt automatisch durch das System (Person „System“
  in der Historie), nicht durch eine Benutzeraktion.
- Archivieren ist nur aus „Veröffentlicht“ möglich; archivierte Bücher können nicht reaktiviert
  werden und bleiben für Administrator, Vertrieb und Redakteure ihres Genres lesend sichtbar
  (siehe FR-028a).
- Das Vier-Augen-Prinzip gilt für die Freigabe; Zurückweisen eigener Bücher ist durch die
  Rollentrennung ohnehin nur für Benutzer mit Redakteur- und Lektor-Rolle relevant und bleibt
  erlaubt.
- Bücher in „In Prüfung“ und „Freigegeben“ sind für alle Rollen inhaltlich gesperrt; Korrekturen
  sind nur nach Zurückweisung im Entwurf möglich.
- Der Vertrieb pflegt Preis/Bestand nur bei veröffentlichten Büchern; vor der Veröffentlichung
  pflegt der Redakteur Preis und Anfangsbestand im Entwurf.
- Die Genre-Zuordnung eines Redakteurs umfasst alle Untergenres; ein Buch ist genau einem Genre
  (beliebiger Ebene) zugeordnet.
- Der Schwellwert für „niedriger Bestand“ ist systemweit fest auf ≤ 5 Exemplare gesetzt. E-Books
  führen ebenfalls einen Bestand (z. B. Lizenzkontingent), damit die Regeln einheitlich sind.
- Die Preisspanne im Kundenfilter bezieht sich auf den Betrag in der Währung des Buches; die
  Beispieldaten verwenden überwiegend EUR.
- Bezahlung, Versand, Stornierung von Bestellungen und eine Bestellhistorie für Kunden sind nicht
  Teil dieses Features.
- Die Oberflächensprache ist Deutsch.
