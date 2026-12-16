# Implementation Plan: Buchkatalog-Verwaltung mit redaktionellem Freigabeprozess

**Branch**: `feature/bookshop` (Feature-Verzeichnis `001-book-catalog-approval`) | **Date**: 2026-12-16 | **Spec**: [spec.md](./spec.md)

**Input**: Feature specification from `specs/001-book-catalog-approval/spec.md`

## Summary

Ein Verlag pflegt seinen Buchkatalog mit dem redaktionellen Lebenszyklus Entwurf → In Prüfung →
Freigegeben → Veröffentlicht → Archiviert. Umsetzung als **SAP CAP (Node.js)**-Anwendung mit
**SQLite** lokal, **SAP Fiori Elements (OData V4)**-Apps je Rolle im Floorplan **List Report / Object Page (LROP)** und Vorbereitung für SAP BTP als
**MTA** mit **XSUAA** (`xs-security.json` mit Scopes, Role-Templates und Role-Collections).

Technischer Ansatz – „CAP-Standard first“ (Constitution V):

- Statusübergänge deklarativ über **CAP Status-Transition Flows** (`@flow.status`, `@from`, `@to`);
  Fiori-Buttons werden dadurch automatisch per `Core.OperationAvailable` gesteuert.
- Berechtigungen deklarativ über `@requires` / `@restrict` inkl. instanzbasierter `where`-Bedingungen
  (Genre-Zuordnung, Status-Sichtbarkeit); ein Service je Rolle.
- Bearbeitung über **Fiori Draft**; Bearbeitungssperre (`@EDIT-013`) über den CAP-Draft-Lock.
- Validierungen über `@mandatory`, `@assert.range`, `@assert` (Constraint-Ausdrücke), `@assert.unique`.
- Eigener Code nur, wo nicht deklarativ abbildbar: ISBN-Prüfziffer, Vier-Augen-Prinzip,
  Statushistorie, automatische Veröffentlichung, atomare Bestandsreduktion, Feld-Sperren je Status.
  Domänenlogik liegt in reinen Funktionen (`srv/domain/*.js`), Handler orchestrieren nur.
- UI-Verhalten über Annotationen (`UI.*`, `Common.*`, `Capabilities.*`, `Criticality`,
  `Common.FilterDefaultValue`); Mock-Benutzer je Rolle über `auth: mocked`.

## Technical Context

**Language/Version**: Node.js 24 (LTS), JavaScript (CommonJS); CDS 10 (`@sap/cds` 10.x, `@sap/cds-dk` 10.x)

**Primary Dependencies**: `@sap/cds`, `@cap-js/sqlite` (dev/test), `@cap-js/hana` (production profile),
`@sap/xssec` (production auth), SAPUI5 / SAP Fiori Elements V4 (`sap.fe.templates`), Standalone
App Router (`@sap/approuter`), HTML5 Application Repository

**Storage**: SQLite – In-Memory für Tests, In-Memory mit CSV-Initialdaten für `cds watch`;
Produktivprofil SAP HANA Cloud (Constitution: Technologie-Konventionen)

**Testing**: `jest` + `jest-cucumber` (Gherkin-Runner) + `cds.test` (Service-Level), reine
Unit-Tests der Domänenfunktionen mit `jest`; Behaviour-Coverage-Report über Skript
`test/behaviour-coverage.js` (Gherkin-Tags ↔ Jest-JSON-Ergebnis)

**Target Platform**: Lokal (`cds watch`, Browser, Fiori-Launchpad-Sandbox); später SAP BTP
Cloud Foundry (MTA: srv, db-deployer, app-router, html5-deployer, xsuaa, hana, html5-repo)

**Project Type**: Web-Anwendung (CAP-Backend + mehrere Fiori-Elements-Frontends)

**Performance Goals**: Demo-Maßstab – Listen und Detailansichten < 1 s lokal; Veröffentlichungs-Job
erreicht `@LIFE-002` (≤ 15 min nach 00:00 Europe/Berlin)

**Constraints**: Kein Custom-UI-Code ohne Begründung; alle Regeln serverseitig (FR-028);
deterministische, isolierte Tests (In-Memory-DB); Oberflächensprache Deutsch

**Scale/Scope**: 7 Demo-Benutzer, ≥ 30 Bücher, ≥ 15 Autoren, 3+ Genre-Ebenen, 71 Gherkin-Szenarien,
5 Rollen, 10 Fiori-Elements-Apps (alle LROP)

## Constitution Check

*GATE: Must pass before Phase 0 research. Re-check after Phase 1 design.*

| # | Prinzip / Regel | Bewertung vor Phase 0 | Nach Phase 1 |
|---|---|---|---|
| I | Gherkin-Spezifikation, 1:1 Akzeptanzkriterien ↔ Szenarien, stabile Tags | ✅ 71 Szenarien in `test/features/`, Tags konsistent (geprüft mit `@cucumber/gherkin`) | ✅ unverändert |
| II | BDD mit Gherkin-Runner, Step-Definitionen gegen CAP-Service (`cds.test`) | ✅ `jest-cucumber` + `cds.test` geplant | ✅ Steps in `test/steps/`, nur Service-Aufrufe |
| III | Behaviour-Coverage 100 %, maschinenlesbarer Report, `npm test` | ✅ Coverage-Skript geplant | ✅ `test/behaviour-coverage.js`, Report `test/reports/behaviour.json` |
| IV | KISS / YAGNI | ✅ ein Service je Rolle, kein Framework über CAP hinaus | ✅ siehe Complexity Tracking (Closure-Tabelle, 10 Apps) |
| V | CAP-Standard first (CDS in `db/`, Services in `srv/`, Annotationen, Draft, generische Handler) | ✅ Flows, `@restrict`, Draft, `@assert` | ✅ Custom-Handler nur für nicht deklarierbare Regeln ([research.md](./research.md) R-04 … R-10) |
| Tech | Plural-PascalCase-Entitäten, camelCase-Elemente, `@requires`/`@restrict`, Struktur `db/ srv/ app/ test/` | ✅ | ✅ [data-model.md](./data-model.md) |
| Workflow | Feature-Branch, PR auf `main`, Quality-Gates (Gherkin-Syntax, Tests grün, Coverage, `cds lint`/ESLint, UI5-Linter + Manifest-Validierung) | ✅ Branch `feature/bookshop` | ✅ npm-Skripte `lint`, `test`, `test:coverage`; UI5-Linter je App; CI-Pipeline `.github/workflows/ci.yml` erzwingt alle Gates |
| MCP | cds-mcp für Modell/Doku, fiori-mcp für App-Generierung, ui5 für Linter, playwright für UI-Verifikation | ✅ cds-mcp & fiori-mcp in Phase 0 genutzt | ✅ App-Generierung per `fiori-mcp` vorgesehen |

**Ergebnis**: Keine unbegründeten Verstöße. Gate bestanden.

## Project Structure

### Documentation (this feature)

```text
specs/001-book-catalog-approval/
├── plan.md              # Dieses Dokument
├── research.md          # Phase 0
├── data-model.md        # Phase 1
├── quickstart.md        # Phase 1
├── contracts/
│   ├── services.md      # OData-Services je Rolle (Entitäten, Aktionen, Fehlertexte)
│   └── authorization.md # Rollen-/Status-Matrix, Mock-User, xs-security (Scopes, Role-Templates, Role-Collections)
├── checklists/
│   └── requirements.md
└── tasks.md             # Phase 2 (/speckit-tasks)
```

### Source Code (repository root)

```text
package.json             # cds-Konfiguration (auth mocked/xsuaa, db sqlite/hana, draft_lock_timeout), npm-Skripte
mta.yaml                 # cds add mta (srv, db-deployer, approuter, html5 repo, xsuaa, hana)
xs-security.json         # Scopes, Role-Templates, Role-Collections
db/
├── schema.cds           # Domänenmodell (namespace bookshop)
└── data/                # Referenzdaten (Codelisten, sap.common-*, Genres, EditorGenres)
srv/
├── catalog-service.cds  # Kunde
├── editorial-service.cds# Redakteur
├── review-service.cds   # Lektor
├── sales-service.cds    # Vertrieb
├── admin-service.cds    # Administrator
├── *-service.js         # dünne Handler (orchestrieren Domänenfunktionen); Flows (@flow.status/@from/@to) je *-service.cds
├── lifecycle.js         # Statushistorie + automatische Veröffentlichung
├── server.js            # registriert Veröffentlichungs-Job (cds.spawn)
└── domain/
    ├── books.js         # isbn normalisieren/prüfen, Pflichtfelder, Feldsperren je Status, Vier-Augen
    ├── orders.js        # Mengenprüfung
    ├── genres.js        # fullName, Closure-Zeilen
    └── calendar.js      # „heute“ in Europe/Berlin, Fälligkeit der Veröffentlichung
app/
├── _i18n/               # messages_de.properties (deutsche Fehlertexte, Overrides für Flows/Draft-Lock)
├── common.cds           # geteilte UI-Annotationen (Labels, Value Helps, Status-Criticality)
├── launchpage.html      # Fiori-Launchpad-Sandbox mit Kacheln je App (lokal)
├── shop/                # Kunde: Katalog & Bestellen
├── editorial/           # Redakteur: Bücher
├── authors/             # Redakteur: Autoren
├── review/              # Lektor: Bücher in Prüfung
├── sales/               # Vertrieb: Preise/Bestand (+ Bestellungen je Buch)
├── orders/              # Vertrieb: alle Bestellungen
├── admin/               # Administrator: alle Bücher, Archivieren
├── genres/              # Administrator: Genre-Hierarchie + Redakteur-Zuordnungen
├── publishers/          # Administrator: Verlage
├── languages/           # Administrator: Sprachen
├── router/              # Standalone App Router (xs-app.json)
├── services.cds         # Sammeldatei der App-Annotationen (using …/annotations, common.cds)
└── */annotations.cds    # UI-Annotationen je App
test/
├── features/            # Gherkin (vorhanden)
├── steps/               # jest-cucumber Step-Definitionen (je Feature-Datei)
├── support/             # cds.test-Setup, Benutzer-Kontexte, Fixtures, gemeinsame Steps (common-steps.js)
├── data/                # Demo-Daten (nur Profil development, CAP-Konvention)
├── unit/                # Unit-Tests der reinen Domänenfunktionen
└── behaviour-coverage.js
.github/workflows/ci.yml # Quality Gates im CI
```

**Structure Decision**: CAP-Standardstruktur (`db/`, `srv/`, `app/`, `test/`) gemäß Constitution.
Ein OData-Service und eine (bzw. mehrere) Fiori-Elements-App(s) je Rolle, damit Aktionen,
Sichtbarkeit und Startliste rein deklarativ je Service/App gesteuert werden. Alle Apps nutzen den
Floorplan **List Report / Object Page** (OData V4, `sap.fe.templates`, Draft wo vorgesehen).

### Parallelisierung (Orchestrator)

Die Umsetzung erfolgt in drei Stufen (Details und Datei-Ownership in [tasks.md](./tasks.md)):

1. **Grundlage (sequenziell)**: Datenmodell, Referenzdaten, Mock-Auth, alle reinen
   Domänenfunktionen, `lifecycle.js`, Message-Bundle, `app/common.cds`, Testinfrastruktur mit
   DB-Fixtures, leere Service-Hüllen und vorregistrierte Apps in `package.json`.
2. **Parallele Tracks**: Redaktion (US1), Lektorat (US2), Shop (US4), Vertrieb (US5),
   Administration (US8), Demo-Daten (US9) – je Track eigener Service, eigene LROP-App(s), eigene
   Step-Datei, eigener Git-Worktree. Geteilte Dateien sind für Tracks read-only.
3. **Integration (sequenziell)**: Merge, service-übergreifende Stories US3, US7, US6 und
   Restszenarien, Quality Gates, BTP-Artefakte.

## Complexity Tracking

| Abweichung / Zusatzaufwand | Warum nötig | Einfachere Alternative verworfen, weil |
|---|---|---|
| Closure-Tabelle `GenreAncestors` (per Handler gepflegt) | Redakteursrechte und Kundenfilter gelten inkl. aller Untergenres beliebiger Tiefe (FR-006, FR-020, FR-023) – in `@restrict where` nur über Pfade/`exists` ausdrückbar | Rekursive Abfragen sind in `@restrict` nicht möglich; JWT-Attribute scheiden aus, weil Zuordnungen zur Laufzeit vom Admin geändert werden (`@ADMIN-005`) |
| 10 Fiori-Elements-Apps (LROP) | Jede FE-App hat genau eine Einstiegsliste; Rollen brauchen unterschiedliche Startlisten/Aktionen (FR-030, FR-034) | Eine App mit rollenabhängigem Verhalten erfordert Custom-Controller-Code |
| Custom-Handler (ISBN-Prüfziffer, Vier-Augen, Feldsperren, Historie, Veröffentlichung, Bestellung) | Nicht deklarativ abbildbar (siehe [research.md](./research.md)) | – |
| Geteilte Domänenlogik vor den Gherkin-Steps (Phase 2: T013–T016) | Parallele Tracks brauchen eine stabile, geteilte Logik; sie entsteht unit-test-first (Tests vor Implementierung). Die Outside-in-Prüfung erfolgt in jedem Track über dessen Szenarien, bevor `@wip` entfernt wird | Rein szenariogetriebene Entwicklung je Track würde dieselbe Logik in mehreren Branches parallel und abweichend entstehen lassen |
| HANA im Produktivprofil zusätzlich zu SQLite | SQLite ist auf SAP BTP Cloud Foundry nicht persistent/unterstützt; Constitution schreibt HANA Cloud produktiv vor | Nur SQLite würde das MTA nicht lauffähig machen |
