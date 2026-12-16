# Bookshop (SAP CAP) Constitution

## Core Principles

### I. Spezifikation als Gherkin-Szenarien (NON-NEGOTIABLE)

- Jede fachliche Spezifikation (Feature, User Story, Akzeptanzkriterium) MUSS im Format
  `Scenario` / `Given` / `When` / `Then` abgelegt werden (optional `And` / `But`,
  `Background`, `Scenario Outline` mit `Examples`).
- Szenarien MÜSSEN in `.feature`-Dateien (Gherkin-Syntax) liegen und versioniert werden;
  Akzeptanzkriterien in `spec.md` MÜSSEN 1:1 einem Szenario entsprechen.
- Jedes Szenario MUSS genau ein beobachtbares Verhalten beschreiben, in fachlicher Sprache
  formuliert sein und darf keine Implementierungsdetails (Tabellen, Klassen, HTTP-Interna)
  enthalten.
- Jedes Szenario MUSS einen eindeutigen, stabilen Namen bzw. Tag (z. B. `@BOOK-001`) tragen,
  damit es Tests und Coverage-Reports zugeordnet werden kann.

**Rationale**: Ein einheitliches, ausführbares Spezifikationsformat schafft eine gemeinsame
Sprache zwischen Fachbereich und Entwicklung und macht Anforderungen direkt testbar.

### II. Behaviour-Driven Development mit Gherkin

- Gherkin ist das verbindliche BDD-Framework des Projekts; Szenarien MÜSSEN über einen
  Gherkin-Runner (z. B. `@cucumber/cucumber` oder `jest-cucumber`) automatisiert ausführbar sein.
- Der Ablauf ist Outside-in: Szenario formulieren → Step-Definitionen schreiben → Test schlägt
  fehl → Implementierung → Test grün → Refactoring.
- Step-Definitionen MÜSSEN wiederverwendbar, frei von Geschäftslogik und gegen die
  CAP-Service-Schnittstelle (z. B. via `cds.test`) formuliert sein.
- Implementierungscode ohne zugehöriges Szenario DARF NICHT gemergt werden.

**Rationale**: BDD stellt sicher, dass nur spezifiziertes Verhalten gebaut wird und jede
Anforderung durch einen automatisierten Nachweis abgesichert ist.

### III. Behaviour-Coverage durch Unit-Tests

- Behaviour-Coverage ist definiert als: Anteil der spezifizierten Szenarien, die durch mindestens
  einen automatisierten, grünen Test nachgewiesen sind.
- Jedes Szenario MUSS durch mindestens einen Unit- bzw. Service-Level-Test abgedeckt sein; die
  Zuordnung erfolgt über den Szenario-Namen bzw. -Tag.
- Die Behaviour-Coverage MUSS 100 % betragen; nicht implementierte Szenarien MÜSSEN explizit
  markiert (z. B. `@wip`) und vom Merge auf `main` ausgeschlossen sein.
- Der Test-Lauf MUSS einen maschinenlesbaren Report (Szenario → Status) erzeugen, der im CI
  ausgewertet wird.
- Tests MÜSSEN deterministisch, isoliert (In-Memory-DB, kein externer Zustand) und lokal per
  `npm test` ausführbar sein.

**Rationale**: Klassische Zeilen-Coverage misst Code, nicht Verhalten. Behaviour-Coverage misst
direkt, ob die zugesagten Anforderungen erfüllt sind, und eignet sich daher als Quality-Gate.

### IV. KISS – Keep It Simple, Stupid

- Code MUSS die einfachste Lösung sein, die alle Szenarien erfüllt; spekulative
  Erweiterbarkeit (YAGNI) ist untersagt.
- Neue Abstraktionen, Schichten oder Abhängigkeiten MÜSSEN im Pull Request begründet werden.
- Funktionen und Handler SOLLEN klein, sprechend benannt und ohne versteckte Seiteneffekte sein;
  Lesbarkeit hat Vorrang vor Cleverness.

**Rationale**: Einfacher Code ist leichter zu verstehen, zu testen und zu ändern und senkt
langfristig Wartungskosten.

### V. CAP-Standard first

- Fachliche Modelle MÜSSEN in CDS (`db/`) definiert, Services in `srv/` exponiert werden.
- Vorhandene CAP-Features (z. B. `@sap/cds/common`, Annotations wie `@readonly`,
  `@assert`, `@restrict`, generische Handler, Draft) MÜSSEN eigener Implementierung
  vorgezogen werden.
- Eigene Event-Handler sind nur zulässig, wenn das Verhalten nicht deklarativ abbildbar ist.

**Rationale**: Der CAP-Standard reduziert Code, ist erprobt und hält das Projekt kompatibel
mit künftigen CAP-Versionen.

## Technologie- & CAP-Konventionen

- Stack: SAP Cloud Application Programming Model (Node.js), CDS, SQLite für lokale
  Entwicklung/Tests, SAP HANA Cloud für produktive Umgebungen.
- Projektstruktur folgt dem CAP-Standard: `db/`, `srv/`, `app/`, `test/`; Gherkin-Features
  liegen unter `test/features/`, Step-Definitionen unter `test/steps/`.
- Benennung von Entitäten im Plural in PascalCase (z. B. `Books`), Elemente in camelCase.
- Autorisierung MUSS deklarativ über `@requires` / `@restrict` erfolgen.
- Abhängigkeiten MÜSSEN in `package.json` gepflegt werden; ungenutzte Pakete sind zu entfernen.

## Entwicklungs-Workflow & Quality Gates

- Jede Änderung erfolgt auf einem Feature-Branch und gelangt ausschließlich per Pull Request auf
  `main`; direkte Pushes auf `main` sind untersagt.
- Reihenfolge: Spezifikation (Gherkin-Szenarien) → Review der Szenarien → Tests →
  Implementierung → Code-Review.
- Quality-Gate vor Merge auf `main` (alle Punkte MÜSSEN erfüllt sein, automatisiert im CI):
  1. Alle Gherkin-Szenarien sind syntaktisch gültig.
  2. Alle Tests sind grün.
  3. Behaviour-Coverage = 100 % (jedes nicht als `@wip` markierte Szenario ist abgedeckt und
     bestanden; `@wip`-Szenarien blockieren den Merge).
  4. Linting (`cds lint` / ESLint) ohne Fehler; bei UI5-Code zusätzlich UI5-Linter und
     Manifest-Validierung ohne Fehler.
  5. Mindestens ein Approval im Code-Review, inklusive Prüfung auf KISS-Konformität.
- Schlägt ein Gate fehl, DARF NICHT gemergt werden; Ausnahmen sind nicht zulässig.

## Einsatz der MCP-Server

Die in `.vscode/mcp.json` konfigurierten MCP-Server sind die verbindliche Wissens- und
Werkzeugquelle für KI-gestützte Entwicklung. Antworten aus dem Modellgedächtnis DÜRFEN NICHT
ungeprüft verwendet werden, wenn ein passender MCP-Server verfügbar ist.

- **cds-mcp** (`@cap-js/mcp-server`) MUSS eingesetzt werden:
  - vor jeder Änderung an CDS-Modellen, Services oder Handlern, um bestehende Entitäten,
    Services, Elemente und Endpunkte des kompilierten Modells nachzuschlagen (`search_model`);
  - bei jeder Frage zu CAP/CDS-Syntax, Annotations, APIs und Best Practices
    (`search_docs`), bevor Code geschrieben oder Eigenimplementierung erwogen wird
    (siehe Prinzip V).
- **fiori-mcp** (`@sap-ux/fiori-mcp-server`) MUSS eingesetzt werden:
  - zum Generieren neuer Fiori-Elements-Apps auf Basis eines CAP-Service oder OData-Service;
  - zum Hinzufügen bzw. Ändern von Fiori-Funktionalität (Seiten, Spalten, Annotations,
    Navigation) über die angebotenen Funktionalitäten statt manueller Anpassung;
  - bei Fragen zu SAP Fiori Elements, Fiori Tools und Annotations-Wirkung (`search_docs`).
- **ui5** (`@ui5/mcp-server`) MUSS eingesetzt werden:
  - beim Anlegen oder Ändern freier UI5-Apps bzw. Custom Extensions (Controller, Views,
    Fragments) für API-Referenz und Guidelines;
  - vor jedem Merge von UI5-Code: `run_ui5_linter` und `run_manifest_validation` MÜSSEN
    ohne Fehler durchlaufen.
- **playwright** (`@playwright/mcp`) MUSS eingesetzt werden:
  - zur Verifikation von UI-Verhalten im Browser, wenn ein Gherkin-Szenario eine
    UI-Interaktion beschreibt;
  - zur Reproduktion und Analyse von UI-Fehlern (Snapshots, Konsole, Netzwerk-Requests).
  - Playwright-MCP ersetzt KEINE automatisierten Tests; Behaviour-Coverage (Prinzip III)
    MUSS durch versionierte Tests im CI nachgewiesen werden.
- Werden Erkenntnisse aus einem MCP-Server abweichend von dessen Empfehlung umgesetzt, MUSS dies
  im Pull Request begründet werden.

## Governance

- Diese Constitution hat Vorrang vor allen anderen Praktiken und Richtlinien des Projekts.
- Änderungen erfolgen per Pull Request mit Begründung, Review und Aktualisierung der
  Versionsnummer; abhängige Artefakte (Specs, Pläne, Tasks) sind bei Bedarf nachzuziehen.
- Versionierung nach Semantic Versioning:
  - MAJOR: Entfernen oder inkompatible Neudefinition von Prinzipien/Gates.
  - MINOR: Neues Prinzip/neuer Abschnitt oder wesentlich erweiterte Vorgaben.
  - PATCH: Klarstellungen, Formulierungen, Tippfehler.
- Jeder Pull Request und jedes Review MUSS die Einhaltung dieser Constitution prüfen;
  zusätzliche Komplexität MUSS begründet werden.

**Version**: 1.1.0 | **Ratified**: 2026-12-16 | **Last Amended**: 2026-12-16
