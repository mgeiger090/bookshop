---

description: "Task list for Buchkatalog-Verwaltung mit redaktionellem Freigabeprozess"
---

# Tasks: Buchkatalog-Verwaltung mit redaktionellem Freigabeprozess

**Input**: Design documents from `specs/001-book-catalog-approval/`

**Prerequisites**: [plan.md](./plan.md), [spec.md](./spec.md), [research.md](./research.md),
[data-model.md](./data-model.md), [contracts/services.md](./contracts/services.md),
[contracts/authorization.md](./contracts/authorization.md), [quickstart.md](./quickstart.md)

**Tests**: Pflicht laut Constitution (Prinzipien II und III): Jedes Gherkin-Szenario in
`test/features/` wird über `jest-cucumber` + `cds.test` automatisiert. Step-Definitionen werden
**zuerst** geschrieben und müssen fehlschlagen. `@wip` wird erst entfernt, wenn alle Szenarien einer
Feature-Datei grün sind.

**Organization**: Drei Stufen, gesteuert von einem Orchestrator-Agenten:

1. **Grundlage (sequenziell)** – Phase 1–2 auf `feature/bookshop`: Datenmodell, alle geteilten Bausteine.
2. **Parallele Tracks (je ein Implementierungs-Agent, eigener Branch + Worktree)** – Phase 3–8: je
   Track ein Service + seine LROP-App(s) + seine Step-Datei. Tracks berühren **nur ihre eigenen
   Dateien** (siehe Datei-Ownership).
3. **Integration (sequenziell)** – Phase 9–14 auf `feature/bookshop`: Merge, service-übergreifende
   Szenarien, Quality Gates, BTP-Readiness.

## Rollen und Ablauf

| Rolle | Arbeitet auf | Verantwortung |
|---|---|---|
| **Orchestrator** | `feature/bookshop` (Integrations-Branch) | Phase 1–2 und 9–14 selbst ausführen oder an genau einen Agenten delegieren; Worktrees anlegen (T024); je Track einen Implementierungs-Agenten mit Task-Range, Worktree-Pfad und Ownership-Liste starten; Rückfragen beantworten; Änderungswünsche an geteilten Dateien auf `feature/bookshop` umsetzen und betroffene Tracks rebasen lassen; Track-Ergebnis prüfen (Definition of Done) und mergen; Tasks in dieser Datei abhaken |
| **Implementierungs-Agent** (je Track) | eigener Branch `feature/bookshop-<track>` im Worktree `../bookshop-worktrees/<track>` | nur die Tasks seines Tracks, nur Dateien laut Ownership; committet im Track-Branch; meldet „fertig“ oder „blockiert: benötigt Änderung an <geteilte Datei>“; merged nie selbst, bearbeitet `tasks.md` nicht |

**Definition of Done je Track** (prüft der Orchestrator vor dem Merge):
1. Alle Track-Szenarien grün (`npx jest test/steps/<feature>.steps.js`) und Unit-Tests grün.
2. `git diff --name-only feature/bookshop...feature/bookshop-<track>` enthält nur Dateien laut Ownership.
3. UI5-Linter und Manifest-Validierung der Track-Apps ohne Fehler.
4. Nach dem Merge ist `npm test` auf `feature/bookshop` grün (Merge-Reihenfolge = Fertigstellungsreihenfolge; noch laufende Tracks rebasen danach auf `feature/bookshop`).

## Format: `[ID] [P?] [Story] Description`

- **[P]**: parallel ausführbar (andere Dateien, keine offenen Abhängigkeiten)
- **[Story]**: zugehörige User Story (US1 … US9)

## Path Conventions

CAP-Standardstruktur laut [plan.md](./plan.md). Alle Apps: SAP Fiori Elements V4,
Floorplan **List Report / Object Page (LROP)**, generiert per fiori-mcp `generate_fiori_app_cap`.
Constitution: `cds-mcp` vor jeder CDS-/Handler-Änderung, `fiori-mcp` für App-Generierung und
FE-Anpassungen, `ui5`-MCP-Linter vor dem Merge von UI5-Code.

## Datei-Ownership der parallelen Tracks

| Track | Story | Agent besitzt (darf ändern) | Feature-Datei / Scope im Track |
|---|---|---|---|
| A Redaktion | US1 | `srv/editorial-service.cds`, `srv/editorial-service.js`, `app/editorial/**`, `app/authors/**`, `test/steps/buch-erfassung.steps.js` | `buch-erfassung.feature` komplett |
| B Lektorat | US2 | `srv/review-service.cds`, `srv/review-service.js`, `app/review/**`, `test/steps/redaktionelle-pruefung.steps.js` | `redaktionelle-pruefung.feature` ohne `@REVIEW-005` |
| C Shop | US4 | `srv/catalog-service.cds`, `srv/catalog-service.js`, `app/shop/**`, `test/steps/katalog-und-bestellung.steps.js` | `katalog-und-bestellung.feature` komplett |
| D Vertrieb | US5 | `srv/sales-service.cds`, `srv/sales-service.js`, `app/sales/**`, `app/orders/**`, `test/steps/vertrieb.steps.js` | `vertrieb.feature` komplett |
| E Administration | US8 | `srv/admin-service.cds`, `srv/admin-service.js`, `app/admin/**`, `app/genres/**`, `app/publishers/**`, `app/languages/**`, `test/steps/administration.steps.js` | `administration.feature` ohne `@ADMIN-004`, `@ADMIN-005`, `@ADMIN-007` |
| F Demo-Daten | US9 | `test/data/bookshop-Authors.csv`, `test/data/bookshop-Publishers.csv`, `test/data/bookshop-Books.csv`, `test/data/bookshop-BookAuthors.csv`, `test/data/bookshop-StatusChanges.csv`, `test/data/bookshop-Orders.csv`, Erweiterung (nur anhängen) von `db/data/bookshop-Genres.csv` und `db/data/bookshop-GenreAncestors.csv`, `app/launchpage.html`, `test/steps/demo.steps.js` | `demo.feature` ohne `@DEMO-004` |

**Regeln für Track-Agenten**:
- Geteilte Dateien (`db/schema.cds`, `srv/domain/**`, `srv/lifecycle.js`, `srv/server.js`,
  `app/common.cds`, `app/services.cds`, `app/_i18n/**`, `package.json`, `test/support/**`) sind **read-only**.
  Benötigte Änderungen werden an den Orchestrator gemeldet und in der Grundlage/Integration umgesetzt.
- Kein `npm install` neuer Pakete. Änderungen von fiori-mcp an `package.json` werden verworfen;
  die nötigen Einträge sind in T023 vorab angelegt.
- `Given`-Schritte setzen ihren Zustand ausschließlich über `test/support/fixtures.js` (direkt in
  der DB), nie über Services anderer Tracks. Wiederkehrende Schritte (Benutzer, Buchstatus, Genre,
  Fehlermeldung) werden aus `test/support/common-steps.js` eingebunden, nicht neu geschrieben.
- Änderungen von fiori-mcp an `app/services.cds` werden verworfen (Einträge vorab in T023).
- Jeder Track arbeitet in einem eigenen Git-Worktree/Branch (T024), merged nie selbst und endet
  mit der Meldung an den Orchestrator (Definition of Done siehe oben).

---

## Phase 1: Setup (Shared Infrastructure) — sequenziell

**Purpose**: Projektinitialisierung

- [X] T001 Initialize CAP Node.js project in repo root with `cds init --add sqlite` (keep existing `specs/`, `test/features/`, `.specify/`), set `name: bookshop`, Node engine `>=24` and `@sap/cds` 10.x in `package.json`
- [X] T002 Add dev dependencies `jest`, `jest-cucumber`, `@cap-js/cds-test`, `@cucumber/gherkin`, `@cucumber/messages`, `eslint`, `@sap/eslint-plugin-cds` via `npm i -D` and configure `jest` (`testMatch`: `test/steps/**/*.steps.js`, `test/unit/**/*.test.js`) in `package.json`
- [X] T003 [P] Configure ESLint with `@sap/eslint-plugin-cds` recommended rules in `eslint.config.mjs` and add npm scripts `lint` (`cds lint && eslint .`), `test` (`jest --json --outputFile=test/reports/jest.json`), `test:coverage` (`npm test; node test/behaviour-coverage.js`) and `watch` (`cds watch`) in `package.json`
- [X] T004 [P] Extend `.gitignore` with `node_modules/`, `gen/`, `mta_archives/`, `test/reports/`, `*.sqlite`, `resources/`

---

## Phase 2: Foundational – Datenmodell & geteilte Bausteine — sequenziell

**Purpose**: Alles, was mehrere Tracks benötigen. Nach dieser Phase sind geteilte Dateien eingefroren.

**⚠️ CRITICAL**: Kein Track startet vor Abschluss dieser Phase (Checkpoint unten)

### Datenmodell

- [ ] T005 Create code lists `BookStatuses` (`code` enum `BookStatusCode` D/R/A/P/X with `criticality`) and `BookFormats` (`code` enum HC/PB/EB) per data-model.md §Codelisten in `db/schema.cds` (namespace `bookshop`)
- [ ] T006 Define entity `Books` in `db/schema.cds` with all elements per data-model.md: `Books.isbn`, `Books.title`, `Books.subtitle`, `Books.authors`, `Books.publisher`, `Books.genre`, `Books.language`, `Books.releaseDate`, `Books.pages`, `Books.format`, `Books.price`, `Books.currency`, `Books.stock`, `Books.blurb`, `Books.keywords`, `Books.status`, `Books.rejectionReason`, `Books.submittedBy`, `Books.lastEditedBy`, `Books.history`, `Books.orders`, calculated `Books.lowStock` and `Books.isRejected`; include `@assert.unique` on `Books.isbn` and `@assert.range` on `Books.price`, `Books.stock`, `Books.pages`
- [ ] T007 Define entities `BookAuthors` (`BookAuthors.book`, `BookAuthors.author`, `BookAuthors.position`, unique (book, author)) and `Authors` (`Authors.name`, `Authors.dateOfBirth`, `Authors.dateOfDeath` with `@assert` „Sterbedatum liegt vor Geburtsdatum“, `Authors.nationality`, `Authors.biography`, `Authors.books`) per data-model.md in `db/schema.cds`
- [ ] T008 Define entities `Genres` (`Genres.name`, `Genres.parent` with `@Core.Immutable`, `Genres.fullName`, `Genres.children`, `Genres.ancestors`, `Genres.editors`, `Genres.books`), `GenreAncestors` (`GenreAncestors.genre`, `GenreAncestors.ancestor`), `EditorGenres` (`EditorGenres.user`, `EditorGenres.genre`, unique (user, genre)) and `Publishers` (`Publishers.name`, unique) per data-model.md in `db/schema.cds`
- [ ] T009 Define entities `StatusChanges` (`StatusChanges.book`, `StatusChanges.fromStatus`, `StatusChanges.toStatus`, `StatusChanges.changedAt`, `StatusChanges.changedBy`, `StatusChanges.comment`) and `Orders` (`Orders.book`, `Orders.quantity` ≥ 1, `Orders.price`, `Orders.currency`, `Orders.customer`, `Orders.orderedAt`) per data-model.md in `db/schema.cds`; run `cds compile db` without errors
- [ ] T010 [P] Create minimal reference CSVs (status/format code lists incl. German texts, currencies EUR, languages de/en/sv, genres Belletristik > Krimi > Skandinavien and Sachbuch > Geschichte incl. `GenreAncestors`, `EditorGenres` alice/bob/david per contracts/authorization.md) in `db/data/bookshop-BookStatuses.csv`, `db/data/bookshop-BookStatuses.texts.csv`, `db/data/bookshop-BookFormats.csv`, `db/data/bookshop-Genres.csv`, `db/data/bookshop-GenreAncestors.csv`, `db/data/bookshop-EditorGenres.csv`, `db/data/sap.common-Languages.csv`, `db/data/sap.common-Currencies.csv`, `db/data/sap.common-Countries.csv` (for `Authors.nationality`, data-model.md); IDs in these files are stable – later tracks only append rows
- [ ] T011 Configure mocked authentication in profile `[development]` with users alice, bob, clara, david, erik, frida, karl and CAP roles per contracts/authorization.md (disable default mock users with `"*": false`), `[production]` auth `xsuaa`, `cds.fiori.draft_lock_timeout: '15min'` and `cds.requires.db.data` per profile (`[development]`: `db/data`, `test/data`; `[test]` and `[production]`: `db/data`, research.md R-01) in `package.json`

### Geteilte Domänenlogik (rein, ohne `cds`/DB)

- [ ] T012 [P] Implement `calendar.today(now, timeZone = 'Europe/Berlin')` and `calendar.isDue(releaseDate, now)` (research.md R-07) in `srv/domain/calendar.js` with unit tests (DST boundaries, 23:59/00:00 Berlin vs. UTC) in `test/unit/calendar.test.js`
- [ ] T013 [P] Implement `books.normalizeIsbn()`, `books.validateIsbn()` (data-model.md `Books.isbn`), `books.missingFields(book)` (submission-required fields per data-model.md `Books.title`, `Books.authors`, `Books.publisher`, `Books.genre`, `Books.language`, `Books.releaseDate`, `Books.pages`, `Books.format`, `Books.price`, `Books.currency`, `Books.blurb`; narrowing: `Books.pages` > 0 except format EB), `books.violatesFourEyes(book, user)` (`Books.submittedBy`, `Books.lastEditedBy`) and `books.lockedFieldChanges(book, changes)` (P: only `Books.price`, `Books.currency`, `Books.stock`; X: „Archivierte Bücher können nicht geändert werden“; else „Bibliografische Daten veröffentlichter Bücher sind gesperrt“) in `srv/domain/books.js` with unit tests in `test/unit/books.test.js`
- [ ] T014 [P] Implement `orders.validateQuantity(quantity)` per data-model.md `Orders.quantity` („Menge muss mindestens 1 sein“) in `srv/domain/orders.js` with unit tests in `test/unit/orders.test.js`
- [ ] T015 [P] Implement `genres.fullNameOf(parent, name)` and `genres.ancestorRows(genreID, parentAncestors)` for `Genres.fullName` and `GenreAncestors` (data-model.md) in `srv/domain/genres.js` with unit tests in `test/unit/genres.test.js`

### Geteilte Laufzeit-Bausteine

- [ ] T016 Implement `lifecycle.recordTransition(tx, bookID, from, to, user, comment)` (`StatusChanges.changedAt`, `StatusChanges.changedBy` incl. `System`, `StatusChanges.comment`) and `lifecycle.publishDueBooks(now)` (A → P for `Books.releaseDate` ≤ `calendar.today(now)`) in `srv/lifecycle.js`; register `cds.spawn({ every: 5 min, user: cds.User.privileged })` on `served` in `srv/server.js` – not in profile `test` (deterministic tests call `publishDueBooks(now)` directly; Constitution III)
- [ ] T017 [P] Create German message bundle with all texts from contracts/services.md and overrides `INVALID_FLOW_TRANSITION_SINGLE`, `INVALID_FLOW_TRANSITION_MULTI` („Aktion im aktuellen Status nicht erlaubt“), `DRAFT_LOCKED_BY_ANOTHER_USER` („Buch wird gerade von {0} bearbeitet“) (research.md R-03, R-05) in `app/_i18n/messages_de.properties` and `app/_i18n/messages.properties`; default locale `de`
- [ ] T018 [P] Create shared UI annotations used by all apps: German labels (`@title`) for all entities/elements, `Common.Text`/`TextArrangement` for associations, value lists for `Books.genre`, `Books.publisher`, `Books.language`, `Books.format`, `BookAuthors.author`, `Books.status` with `Criticality` from `BookStatuses.criticality`, `Books.lowStock` and `Books.isRejected` criticality, `StatusChanges` line item sorted by `StatusChanges.changedAt` in `app/common.cds`

### Testinfrastruktur & Parallelisierung

- [ ] T019 Create test support: `cds.test()` bootstrap (in-memory SQLite), HTTP client per mock user (Basic-Auth), injectable clock, `expectRejected(promise, message)`, and DB-level fixtures `givenBook(title, {status, genre, releaseDate, stock, submittedBy, lastEditedBy, …})`, `givenOrder(…)`, `givenAuthor(…)` that upsert by title, use the ISBN prefix `979-1` reserved for tests (demo data uses `978`) and default `Books.releaseDate` to a future date (otherwise `approve` publishes immediately) in `test/support/setup.js`, `test/support/users.js`, `test/support/fixtures.js`; reset the DB before every scenario (`beforeEach` → `test.data.reset()`, Constitution III); verify that `cds.test` runs in profile `test` (only `db/data` loaded); configure jest-cucumber `scenariosMustMatchFeatureFile: false` so tracks can bind subsets of a feature file
- [ ] T020 Create reusable jest-cucumber step library (Constitution II) for recurring steps across features – `{user} hat die Rolle {rolle}`, `das Buch {titel} hat den Status {status}` (incl. genre/release-date variants), `wird … mit dem Hinweis {text} abgelehnt`, `erhält {user} den Hinweis {text}` – exported as functions to register inside each `defineFeature` in `test/support/common-steps.js`
- [ ] T021 [P] Implement behaviour-coverage report: parse `test/features/*.feature` with `@cucumber/gherkin`, map scenario titles to jest-cucumber results from `test/reports/jest.json`, write `test/reports/behaviour.json` (tag → status), exit ≠ 0 if any scenario is missing, failing or tagged `@wip` (research.md R-15) in `test/behaviour-coverage.js`
- [ ] T022 Spike (research.md R-04): verify `@restrict where` with nested `exists` path via `Books.genre` → `Genres.ancestors` → `GenreAncestors.ancestor` → `Genres.editors` (`EditorGenres.user = $user`) on `@cap-js/sqlite`; if unsupported, add flat view `EditorGenreScopes` to `db/schema.cds`; record result in `specs/001-book-catalog-approval/research.md` (R-04)
- [ ] T023 Pre-register all 10 apps (shop, editorial, authors, review, sales, orders, admin, genres, publishers, languages) in `package.json` (`sapux` list and `watch-<app>` scripts as fiori-mcp would generate), create `app/services.cds` with `using from './common';` plus one `using from './<app>/annotations';` per app (and an empty `app/<app>/annotations.cds` each), and create empty service files `srv/catalog-service.cds`, `srv/editorial-service.cds`, `srv/review-service.cds`, `srv/sales-service.cds`, `srv/admin-service.cds` with only `using` + `service … @(requires: '<Role>') {}` so tracks never touch shared files
- [ ] T024 (Orchestrator) Run `npm test` (unit tests green, all scenarios reported open), commit foundation on `feature/bookshop` and create one git worktree + branch per track with `git worktree add -b <branch> ../bookshop-worktrees/<track> feature/bookshop` and `npm ci` in each worktree (`feature/bookshop-us1-editorial`, `-us2-review`, `-us4-shop`, `-us5-sales`, `-us8-admin`, `-us9-demo`) in `../bookshop-worktrees/`

**Checkpoint (Freigabe für Parallelisierung)**: Modell kompiliert, Mock-User melden sich an, Domänen-Unit-Tests grün, Fixtures setzen jeden Status, Worktrees angelegt

---

## Phase 3: Track A – User Story 1: Redakteur erfasst Bücher und Autoren und reicht sie ein (Priority: P1) 🎯 MVP — parallel

**Goal**: Redakteure legen Autoren und Bücher in ihren Genres als Entwurf an, bearbeiten sie mit Sperre und reichen vollständige Entwürfe ein.

**Independent Test**: `@EDIT-001` … `@EDIT-013` in `test/features/buch-erfassung.feature` grün; Quickstart-Szenarien 3 und 4.

### Tests for User Story 1 ⚠️

- [ ] T025 [US1] Write step definitions for (using `test/support/common-steps.js`) `@EDIT-001`–`@EDIT-013` against `EditorialService` (Givens via fixtures) in `test/steps/buch-erfassung.steps.js`; confirm they fail

### Implementation for User Story 1

- [ ] T026 [US1] Define `EditorialService` with draft-enabled `Books` (incl. `authors` ordered by `BookAuthors.position`, read-only `history`), draft-enabled `Authors`, scoped `Genres` value help, read-only `Publishers`, `Languages`, `BookFormats`, `Currencies`; `@restrict` genre scope per T022 result; element `isMine`; `@flow.status: status` with `submit` `@from: #Draft @to: #InReview`; `@Capabilities.DeleteRestrictions.Deletable: false` on `Books` (contracts/services.md) in `srv/editorial-service.cds`
- [ ] T027 [US1] Implement handlers in `srv/editorial-service.js`: before `SAVE` normalize/validate `Books.isbn`, set `Books.lastEditedBy`, reject genre outside scope („Keine Berechtigung für dieses Genre“); before `EDIT`/`UPDATE` reject non-draft („Nur Entwürfe können bearbeitet werden“, published books via `books.lockedFieldChanges`); before `submit` reject `books.missingFields` („Pflichtfeld fehlt: <Feld>“); after `submit` set `Books.submittedBy`, clear `Books.rejectionReason`, `lifecycle.recordTransition`; before `DELETE` on `Books` („Bücher können nicht gelöscht werden“) and on `Authors` with assigned `Authors.books` („Autor ist Büchern zugeordnet“)
- [ ] T028 [US1] Verify draft-lock message for `@EDIT-013` uses the override from `app/_i18n/messages_de.properties`; if the placeholder argument differs, report to orchestrator (shared file) and test against the delivered text in `test/steps/buch-erfassung.steps.js`
- [ ] T029 [US1] Generate LROP app `editorial` on `EditorialService.Books` via fiori-mcp in `app/editorial/`; in `app/editorial/annotations.cds` add LineItem, SelectionFields, HeaderInfo, Facets „Metadaten“, „Autoren“, „Statushistorie“, `submit` button, start-list defaults (FR-030: `status_code = 'D'`, `isMine = true` via `Common.FilterDefaultValue`) and rejected marker on `Books.isRejected`
- [ ] T030 [P] [US1] Generate LROP app `authors` on `EditorialService.Authors` via fiori-mcp in `app/authors/` with annotations in `app/authors/annotations.cds`
- [ ] T031 [US1] Make all `@EDIT-*` scenarios pass in `test/steps/buch-erfassung.steps.js`, run ui5 linter for `app/editorial/` and `app/authors/`, remove `@wip` from `test/features/buch-erfassung.feature`

**Checkpoint**: Track A merge-bereit

---

## Phase 4: Track B – User Story 2: Lektor prüft Bücher nach dem Vier-Augen-Prinzip (Priority: P1) — parallel

**Goal**: Lektoren sehen alle Bücher in Prüfung, geben frei oder weisen mit Begründung zurück; eigene Bücher können nicht freigegeben werden.

**Independent Test**: `@REVIEW-001` … `@REVIEW-010` außer `@REVIEW-005` grün; Quickstart-Szenarien 5 und 6.

### Tests for User Story 2 ⚠️

- [ ] T032 [US2] Write step definitions for (using `test/support/common-steps.js`) `@REVIEW-001`–`@REVIEW-010` except `@REVIEW-005` against `ReviewService` (Givens via fixtures with `Books.submittedBy`/`Books.lastEditedBy`) in `test/steps/redaktionelle-pruefung.steps.js`; confirm they fail

### Implementation for User Story 2

- [ ] T033 [US2] Define `ReviewService` with read-only `Books where status.code = 'R'` incl. `authors`, `history`, calculated `canApprove` with `coalesce` on `Books.submittedBy`/`Books.lastEditedBy` (research.md R-09); `@flow.status`, `approve` `@from: #InReview @to: #Approved` with `@Core.OperationAvailable: (:in.canApprove)`, `reject(reason)` `@from: #InReview @to: #Draft` in `srv/review-service.cds`
- [ ] T034 [US2] Implement handlers in `srv/review-service.js`: before `approve` reject `books.violatesFourEyes` („Vier-Augen-Prinzip: eigene Bücher können nicht freigegeben werden“); before `reject` require `reason` („Begründung erforderlich“); after `reject` set `Books.rejectionReason` and record transition with `StatusChanges.comment`; after `approve` record transition and call `lifecycle.publishDueBooks(now)` (`@LIFE-003`); reject writes on `Books` („Keine Berechtigung“)
- [ ] T035 [US2] Generate LROP app `review` on `ReviewService.Books` via fiori-mcp in `app/review/` with annotations (actions `approve`, `reject` with parameter dialog, Facets „Metadaten“, „Autoren“, „Statushistorie“) in `app/review/annotations.cds`
- [ ] T036 [US2] Make the track's `@REVIEW-*` scenarios pass in `test/steps/redaktionelle-pruefung.steps.js`, run ui5 linter for `app/review/` (keep `@wip` until `@REVIEW-005` is done in T069)

**Checkpoint**: Track B merge-bereit

---

## Phase 5: Track C – User Story 4: Kunde sucht und bestellt Bücher (Priority: P2) — parallel

**Goal**: Kunden sehen nur veröffentlichte Bücher, suchen/filtern und bestellen; Bestand wird korrekt reduziert.

**Independent Test**: `@SHOP-001` … `@SHOP-009` grün; Quickstart-Szenario 1.

### Tests for User Story 4 ⚠️

- [ ] T037 [US4] Write step definitions for (using `test/support/common-steps.js`) `@SHOP-001`–`@SHOP-009` (parallel orders for `@SHOP-009` via `Promise.all`) in `test/steps/katalog-und-bestellung.steps.js`; confirm they fail

### Implementation for User Story 4

- [ ] T038 [US4] Define `CatalogService` with read-only `Books where status.code = 'P'` (without internal fields), `genreScope` association on `GenreAncestors`, `@cds.search` on `Books.title`, `Books.subtitle`, `Books.keywords` and author names, read-only value-help entities, `@flow.status` and `order(quantity: Integer)` `@from: #Published` in `srv/catalog-service.cds`
- [ ] T039 [US4] Implement `order` handler in `srv/catalog-service.js`: `orders.validateQuantity`, atomic `UPDATE … SET stock = stock - :q WHERE ID = :id AND stock >= :q` on `Books.stock` („Nicht genügend Bestand“ if 0 rows), insert `Orders` with `Orders.price`, `Orders.currency` copied from book, `Orders.customer`, `Orders.orderedAt` (data-model.md)
- [ ] T040 [US4] Generate LROP app `shop` on `CatalogService.Books` via fiori-mcp in `app/shop/`; in `app/shop/annotations.cds` SelectionFields genre (`genreScope/ancestor_ID`), author (`authors/author_ID`), language, price (range), format and `order` action with quantity dialog; if FE does not offer the 1:n genre filter, implement the before-`READ` fallback (research.md R-06) in `srv/catalog-service.js`
- [ ] T041 [US4] Make all `@SHOP-*` scenarios pass, run ui5 linter for `app/shop/`, remove `@wip` from `test/features/katalog-und-bestellung.feature`

**Checkpoint**: Track C merge-bereit

---

## Phase 6: Track D – User Story 5: Vertrieb pflegt Preise und Bestand und sieht Bestellungen (Priority: P2) — parallel

**Goal**: Vertrieb ändert Preis/Bestand veröffentlichter Bücher und sieht alle Bestellungen.

**Independent Test**: `@SALES-001` … `@SALES-007` grün (Bestellungen via `givenOrder`); Quickstart-Szenario 7.

### Tests for User Story 5 ⚠️

- [ ] T042 [US5] Write step definitions for (using `test/support/common-steps.js`) `@SALES-001`–`@SALES-007` in `test/steps/vertrieb.steps.js`; confirm they fail

### Implementation for User Story 5

- [ ] T043 [US5] Define `SalesService` with draft-enabled `Books where status.code in ('P','X')` (all fields `@readonly` except `Books.price`, `Books.currency`, `Books.stock`), association `orders`, read-only `Orders` in `srv/sales-service.cds`
- [ ] T044 [US5] Implement handlers in `srv/sales-service.js`: before `UPDATE`/`SAVE` reject via `books.lockedFieldChanges` and range violations on `Books.price`/`Books.stock` with the messages of `@SALES-004`; before `DELETE` („Bücher können nicht gelöscht werden“)
- [ ] T045 [US5] Generate LROP app `sales` on `SalesService.Books` via fiori-mcp in `app/sales/`; in `app/sales/annotations.cds` Facets „Metadaten“, „Autoren“, „Statushistorie“, „Bestellungen“, editable price/stock, low-stock indicator on `Books.lowStock`, default `UI.SelectionVariant` `status_code = 'P'` and stock > 0 (FR-030, `@LIST-001`)
- [ ] T046 [P] [US5] Generate LROP app `orders` on `SalesService.Orders` via fiori-mcp in `app/orders/` with annotations (book, quantity, price, customer, time) in `app/orders/annotations.cds` (`@SALES-006`)
- [ ] T047 [US5] Make all `@SALES-*` scenarios pass, run ui5 linter for `app/sales/` and `app/orders/`, remove `@wip` from `test/features/vertrieb.feature`

**Checkpoint**: Track D merge-bereit

---

## Phase 7: Track E – User Story 8: Administrator pflegt Stammdaten, Genre-Zuordnungen und archiviert (Priority: P3) — parallel

**Goal**: Admin sieht alle Bücher, archiviert, pflegt Genres (hierarchisch, mit Redakteur-Zuordnungen), Verlage und Sprachen; verwendete Stammdaten sind löschgeschützt.

**Independent Test**: `@ADMIN-001`, `@ADMIN-002`, `@ADMIN-003`, `@ADMIN-006` grün; Archivieren manuell (Quickstart 8).

### Tests for User Story 8 ⚠️

- [ ] T048 [US8] Write step definitions for (using `test/support/common-steps.js`) `@ADMIN-001`, `@ADMIN-002`, `@ADMIN-003`, `@ADMIN-006` against `AdminService` in `test/steps/administration.steps.js`; confirm they fail

### Implementation for User Story 8

- [ ] T049 [US8] Define `AdminService` with read-only `Books` (all status, `history`), `@flow.status` + `archive` `@from: #Published @to: #Archived`; draft-enabled `Genres` with composition `editors` (`EditorGenres.user`, `EditorGenres.genre`); CRUD `Publishers`, `Languages` in `srv/admin-service.cds`
- [ ] T050 [US8] Implement handlers in `srv/admin-service.js`: after `archive` record transition; before `UPDATE`/`DELETE` on `Books` reject via `books.lockedFieldChanges` / „Bücher können nicht gelöscht werden“; after `CREATE` of `Genres` set `Genres.fullName` and insert `GenreAncestors` via `srv/domain/genres.js`; before `DELETE` reject used `Genres.books` („Genre wird noch verwendet“), used `Publishers`/`Languages`
- [ ] T051 [US8] Generate LROP app `admin` on `AdminService.Books` via fiori-mcp in `app/admin/` with annotations (`archive` action, unfiltered start list „Alle Bücher“, status criticality, low-stock indicator) in `app/admin/annotations.cds`
- [ ] T052 [P] [US8] Generate LROP app `genres` on `AdminService.Genres` (Object Page table `editors`) via fiori-mcp in `app/genres/` with annotations in `app/genres/annotations.cds`
- [ ] T053 [P] [US8] Generate LROP apps `publishers` and `languages` on `AdminService.Publishers`/`AdminService.Languages` via fiori-mcp in `app/publishers/` and `app/languages/` with annotations in their `annotations.cds`
- [ ] T054 [US8] Make the track's `@ADMIN-*` scenarios pass, run ui5 linter for `app/admin/`, `app/genres/`, `app/publishers/`, `app/languages/` (keep `@wip` until T070)

**Checkpoint**: Track E merge-bereit

---

## Phase 8: Track F – User Story 9: Demo-Benutzer und Beispieldaten (Priority: P2) — parallel

**Goal**: Realistische Beispieldaten und lokale Launchpad-Sandbox.

**Independent Test**: `@DEMO-001` … `@DEMO-003` grün.

### Tests for User Story 9 ⚠️

- [ ] T055 [US9] Write step definitions for (using `test/support/common-steps.js`) `@DEMO-001`–`@DEMO-003` (mock-user config; load `test/data` explicitly into the scenario's in-memory DB, then count) in `test/steps/demo.steps.js`; confirm they fail

### Implementation for User Story 9

- [ ] T056 [P] [US9] Extend genre hierarchy (≥ 3 levels) by appending rows only (existing IDs unchanged) with consistent `Genres.fullName` and `GenreAncestors` closure rows in `db/data/bookshop-Genres.csv` and `db/data/bookshop-GenreAncestors.csv`
- [ ] T057 [P] [US9] Create ≥ 15 authors (incl. „Lena Berg“) with valid `Authors.dateOfBirth`/`Authors.dateOfDeath` in `test/data/bookshop-Authors.csv` and publishers (`Publishers.name`) in `test/data/bookshop-Publishers.csv`
- [ ] T058 [US9] Create ≥ 30 books in all 5 status with valid `Books.isbn` (prefix 978), `BookAuthors.position` (≥ 1 multi-author book), special cases from data-model.md §Beispieldaten (future-dated approved book, rejected book with `Books.rejectionReason`, published book with `Books.stock` ≤ 5, book in review with `Books.submittedBy = david`) and matching `StatusChanges` rows in `test/data/bookshop-Books.csv`, `test/data/bookshop-BookAuthors.csv`, `test/data/bookshop-StatusChanges.csv` (set `Books.submittedBy` and `Books.lastEditedBy` for all non-draft books)
- [ ] T059 [P] [US9] Create sample orders for published books in `test/data/bookshop-Orders.csv`
- [ ] T060 [US9] Create local Fiori launchpad sandbox with one tile per app (shop, editorial, authors, review, sales, orders, admin, genres, publishers, languages) in `app/launchpage.html`
- [ ] T061 [US9] Make `@DEMO-001`–`@DEMO-003` pass in `test/steps/demo.steps.js` (keep `@wip` until `@DEMO-004` in T071)

**Checkpoint**: Track F merge-bereit

---

## Phase 9: Integration – Merge der Tracks — sequenziell

**Purpose**: Tracks zusammenführen, Gesamtsystem lauffähig

- [ ] T062 (Orchestrator) Merge each finished track branch into `feature/bookshop` as soon as its Definition of Done is met (order = completion order, rebase remaining tracks afterwards); after the last merge remove the worktrees in `../bookshop-worktrees/` and delete the track branches
- [ ] T063 Run full `npm test` and `cds watch` smoke test with each mock user against `app/launchpage.html` (lists and object pages respond locally in < 1 s, plan.md Performance Goals); fix integration defects in the owning files

---

## Phase 10: User Story 3 – Lebenszyklus und Statushistorie (Priority: P1) — sequenziell, service-übergreifend

**Goal**: Automatische Veröffentlichung, Feldsperren über alle Services, Archivierung, Löschverbot, chronologische Historie.

**Independent Test**: `@LIFE-001` … `@LIFE-009` in `test/features/lebenszyklus.feature` grün.

- [ ] T064 [US3] Write step definitions for `@LIFE-001`–`@LIFE-009` (clock injection for `@LIFE-002`; alice/erik/frida via their services for `@LIFE-004`, `@LIFE-009`) in `test/steps/lebenszyklus.steps.js`; confirm failing ones
- [ ] T065 [US3] Fix gaps found by T064 in the owning files (`srv/lifecycle.js`, `srv/server.js`, `srv/*-service.js`) and make all `@LIFE-*` scenarios pass, documenting each fix in the PR description; remove `@wip` from `test/features/lebenszyklus.feature`

---

## Phase 11: User Story 7 – Serverseitige Durchsetzung der Berechtigungen (Priority: P1) — sequenziell, service-übergreifend

**Goal**: Rollen-, Status- und Genre-Regeln greifen auch bei direkten Aufrufen; Sichtbarkeit je Rolle (FR-028a).

**Independent Test**: `@AUTH-001` … `@AUTH-005` in `test/features/berechtigungen.feature` grün.

- [ ] T066 [US7] Write step definitions for `@AUTH-001`–`@AUTH-005` (direct OData calls per user; verify unchanged data and `StatusChanges`) in `test/steps/berechtigungen.steps.js`; confirm failing ones
- [ ] T067 [US7] Align `@requires`/`@restrict` of all services with the matrices in contracts/authorization.md (anonymous → 401, not visible → 404 „Buch nicht gefunden“) in `srv/catalog-service.cds`, `srv/editorial-service.cds`, `srv/review-service.cds`, `srv/sales-service.cds`, `srv/admin-service.cds`; make all `@AUTH-*` scenarios pass; remove `@wip` from `test/features/berechtigungen.feature`

---

## Phase 12: User Story 6 – Rollenspezifische Arbeitslisten und Detailansicht (Priority: P2) — sequenziell, app-übergreifend

**Goal**: Startlisten, Statusfarben, Markierungen, Detailabschnitte und Aktionen nur bei Erlaubnis – über alle Apps konsistent.

**Independent Test**: `@LIST-001` … `@LIST-007` grün; visuelle Prüfung per Playwright-MCP.

- [ ] T068 [US6] Write step definitions for `@LIST-001`–`@LIST-007` verifying `$metadata` annotations (`Common.FilterDefaultValue`, `UI.SelectionVariant`, `Criticality`, `UI.Facets`, `Core.OperationAvailable`) plus per-user data (`isMine`, `Books.isRejected`, `Books.lowStock`, `canApprove`) in `test/steps/arbeitslisten.steps.js`; fix deviations in `app/*/annotations.cds` or `app/common.cds`; verify UI once via Playwright-MCP; remove `@wip` from `test/features/arbeitslisten.feature`

---

## Phase 13: Service-übergreifende Restszenarien — sequenziell

**Purpose**: Szenarien, die in den Tracks bewusst ausgelassen wurden

- [ ] T069 [US2] Add `@REVIEW-005` (alice sees rejection reason in `EditorialService`) to `test/steps/redaktionelle-pruefung.steps.js`, make it pass, remove `@wip` from `test/features/redaktionelle-pruefung.feature`
- [ ] T070 [US8] Add `@ADMIN-004`, `@ADMIN-005` (assignment effect in `EditorialService`) and `@ADMIN-007` (alice deletes author) to `test/steps/administration.steps.js`, make them pass, remove `@wip` from `test/features/administration.feature`
- [ ] T071 [US9] Add `@DEMO-004` (full run-through alice → clara → alice → clara → karl) to `test/steps/demo.steps.js`, make it pass, remove `@wip` from `test/features/demo.feature`

---

## Phase 14: Polish, BTP-Readiness & Quality Gates — sequenziell

- [ ] T072 Add deployment artifacts with `cds add hana,xsuaa,html5-repo,approuter,mta` (HANA only in `[production]`) producing `mta.yaml`, `app/router/xs-app.json`, `app/router/package.json` and HTML5 modules for all 10 apps
- [ ] T073 Regenerate `xs-security.json` via `cds compile srv --to xsuaa` and add role-collections `Bookshop_Customer`, `Bookshop_Editor`, `Bookshop_Reviewer`, `Bookshop_Sales`, `Bookshop_Admin` per contracts/authorization.md in `xs-security.json`
- [ ] T074 [P] Add FLP inbounds (`crossNavigation`) for Work-Zone readiness in every `app/*/webapp/manifest.json`
- [ ] T075 [P] Run ui5-MCP `run_ui5_linter` and `run_manifest_validation` for every app in `app/*/` and fix findings
- [ ] T076 Run `npm run lint` and fix all `cds lint`/ESLint findings across `db/`, `srv/`, `test/`
- [ ] T077 Run `npm run test:coverage`; ensure 71/71 scenarios green and no `@wip` left in `test/features/*.feature`; report in `test/reports/behaviour.json`
- [ ] T078 Create CI pipeline enforcing all Constitution quality gates on every PR to `main`: Gherkin syntax check (`@cucumber/gherkin` parse of `test/features/*.feature`), `npm test`, `npm run test:coverage` (fail on < 100 % or `@wip`, upload `test/reports/behaviour.json` as artifact), `npm run lint`, UI5 linter (`npx @ui5/linter` per app) and manifest validation in `.github/workflows/ci.yml`
- [ ] T079 Run `mbt build` to validate `mta.yaml` produces `mta_archives/bookshop_*.mtar`
- [ ] T080 [P] Write `README.md` (start, mock users, apps, tests, deployment) referencing `specs/001-book-catalog-approval/quickstart.md`
- [ ] T081 Execute the manual validation table of `specs/001-book-catalog-approval/quickstart.md` with each mock user incl. SC-005 (book found in ≤ 3 interactions) and SC-002 (run-through < 5 min) (Playwright-MCP for UI checks) and record results in the PR description

---

## Dependencies & Execution Order

### Phase Dependencies

```text
Phase 1 ─▶ Phase 2 ─┬─▶ Track A (US1) ─┐
                    ├─▶ Track B (US2) ─┤
                    ├─▶ Track C (US4) ─┤
                    ├─▶ Track D (US5) ─┼─▶ Phase 9 Merge ─▶ 10 (US3) ─▶ 11 (US7) ─▶ 12 (US6) ─▶ 13 ─▶ 14
                    ├─▶ Track E (US8) ─┤
                    └─▶ Track F (US9) ─┘
```

- **Phase 1–2**: sequenziell, blockiert alle Tracks
- **Phase 3–8**: vollständig parallel – keine gemeinsamen Dateien, keine Laufzeitabhängigkeit
  zwischen Tracks (Givens über Fixtures, geteilte Logik aus Phase 2)
- **Phase 9–14**: sequenziell nach Abschluss aller Tracks

### Warum die Tracks unabhängig sind

| Potenzielle Kopplung | Auflösung |
|---|---|
| US2 braucht eingereichte Bücher aus US1 | `givenBook(…, {status: 'R', submittedBy})` |
| US3-Logik (Historie, Veröffentlichung, Feldsperren) in mehreren Services | als geteilte Funktionen in Phase 2 (T013, T016), Tracks rufen sie nur auf |
| Flow-Annotationen in einer Datei `srv/flows.cds` | je Service in der eigenen `*-service.cds` |
| fiori-mcp ändert `package.json` | Einträge vorab in T023; Änderungen im Track verwerfen |
| Gemeinsame UI-Konventionen (Labels, Status-Farben, Value Helps) | zentral in `app/common.cds` (T018) |
| Demo-CSVs kollidieren mit Test-Fixtures | Fixtures upserten per Titel, ISBN-Präfix `979-1` nur für Tests |
| Szenarien über mehrere Services | in Phase 10–13 verschoben |

### Within Each Track

Step-Definitionen (fehlschlagend) → CDS-Service inkl. Flow → Handler → LROP-App(s) mit Annotationen → Szenarien grün → UI5-Linter

---

## Parallel Example: Orchestrator nach Phase 2

```bash
# Orchestrator (auf feature/bookshop) startet je einen Implementierungs-Agenten pro Worktree:
Agent A  cwd=../bookshop-worktrees/us1-editorial  branch=feature/bookshop-us1-editorial  "Execute T025–T031"
Agent B  cwd=../bookshop-worktrees/us2-review     branch=feature/bookshop-us2-review     "Execute T032–T036"
Agent C  cwd=../bookshop-worktrees/us4-shop       branch=feature/bookshop-us4-shop       "Execute T037–T041"
Agent D  cwd=../bookshop-worktrees/us5-sales      branch=feature/bookshop-us5-sales      "Execute T042–T047"
Agent E  cwd=../bookshop-worktrees/us8-admin      branch=feature/bookshop-us8-admin      "Execute T048–T054"
Agent F  cwd=../bookshop-worktrees/us9-demo       branch=feature/bookshop-us9-demo       "Execute T055–T061"
# Jeder Prompt enthält: Task-Range, Ownership-Liste des Tracks, Verweis auf specs/001-book-catalog-approval/*.md,
# „geteilte Dateien read-only – Bedarf melden“, „nicht mergen, tasks.md nicht ändern“.
# Orchestrator: Meldungen einsammeln → DoD prüfen → mergen → übrige Tracks rebasen → nächste Meldung.
```

## Parallel Example: innerhalb Phase 2

```bash
Task: "T012 calendar.js + tests"   Task: "T013 books.js + tests"   Task: "T014 orders.js + tests"
Task: "T015 genres.js + tests"     Task: "T017 messages_de"        Task: "T018 app/common.cds"
Task: "T021 behaviour-coverage.js"
```

---

## Implementation Strategy

### MVP First

1. Phase 1–2 (Grundlage)
2. Track A (US1) + Track B (US2) + Track E (US8, für Archivieren) → Merge → Phase 10 (US3) → Phase 11 (US7)
3. **STOP & VALIDATE**: redaktioneller Prozess Ende-zu-Ende

### Volle Parallelisierung (empfohlen mit Orchestrator)

1. Phase 1–2 durch einen Agenten
2. Alle sechs Tracks gleichzeitig
3. Integration Phase 9–14 durch einen Agenten; erst danach PR auf `main` (keine `@wip`-Szenarien)

---

## Notes

- [P] = andere Dateien, keine offenen Abhängigkeiten
- Domänenfunktionen bleiben rein (kein `cds`/DB-Zugriff); Handler orchestrieren nur
- Commit je Task bzw. logischer Gruppe im jeweiligen Track-Branch
- Abweichungen von MCP-Empfehlungen im PR begründen (Constitution)
