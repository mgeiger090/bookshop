---

description: "Task list for Buchkatalog-Verwaltung mit redaktionellem Freigabeprozess"
---

# Tasks: Buchkatalog-Verwaltung mit redaktionellem Freigabeprozess

**Input**: Design documents from `specs/001-book-catalog-approval/`

**Prerequisites**: [plan.md](./plan.md), [spec.md](./spec.md), [research.md](./research.md),
[data-model.md](./data-model.md), [contracts/services.md](./contracts/services.md),
[contracts/authorization.md](./contracts/authorization.md), [quickstart.md](./quickstart.md)

**Tests**: Pflicht laut Constitution (Prinzipien II und III): Jedes Gherkin-Szenario in
`test/features/` wird über `jest-cucumber` + `cds.test` automatisiert. Je Story werden die
Step-Definitionen **zuerst** geschrieben und müssen fehlschlagen, bevor implementiert wird. Erst wenn
alle Szenarien einer Feature-Datei grün sind, wird deren `@wip`-Tag entfernt.

**Organization**: Tasks sind nach User Story gruppiert; Phasen folgen der Priorität
(P1: US1, US2, US3, US7 → P2: US4, US5, US6, US9 → P3: US8).

## Format: `[ID] [P?] [Story] Description`

- **[P]**: parallel ausführbar (andere Dateien, keine offenen Abhängigkeiten)
- **[Story]**: zugehörige User Story (US1 … US9)

## Path Conventions

CAP-Standardstruktur laut [plan.md](./plan.md): `db/`, `srv/`, `srv/domain/`, `app/<app>/`,
`test/features/`, `test/steps/`, `test/support/`, `test/unit/`. Regeln aus der Constitution:
`cds-mcp` (`search_model`, `search_docs`) vor jeder CDS-/Handler-Änderung, `fiori-mcp` für
App-Generierung und FE-Änderungen, `ui5`-MCP-Linter vor dem Merge von UI5-Code.

---

## Phase 1: Setup (Shared Infrastructure)

**Purpose**: Projektinitialisierung

- [ ] T001 Initialize CAP Node.js project in repo root with `cds init --add sqlite` (keep existing `specs/`, `test/features/`, `.specify/`), set `name: bookshop`, Node engine `>=24` and `@sap/cds` 10.x in `package.json`
- [ ] T002 Add dev dependencies `jest`, `jest-cucumber`, `@cap-js/cds-test`, `@cucumber/gherkin`, `@cucumber/messages`, `eslint`, `@sap/eslint-plugin-cds` via `npm i -D` and configure `jest` (`testMatch`: `test/steps/**/*.steps.js`, `test/unit/**/*.test.js`) in `package.json`
- [ ] T003 [P] Configure ESLint with `@sap/eslint-plugin-cds` recommended rules in `eslint.config.mjs` and add npm scripts `lint` (`cds lint && eslint .`), `test` (`jest --json --outputFile=test/reports/jest.json`), `test:coverage` (`npm test; node test/behaviour-coverage.js`) and `watch` (`cds watch`) in `package.json`
- [ ] T004 [P] Extend `.gitignore` with `node_modules/`, `gen/`, `mta_archives/`, `test/reports/`, `*.sqlite`, `resources/`

---

## Phase 2: Foundational (Blocking Prerequisites)

**Purpose**: Domänenmodell, Authentifizierung, Testinfrastruktur und gemeinsame Lebenszyklus-Bausteine, die alle Stories benötigen

**⚠️ CRITICAL**: Keine Story-Arbeit vor Abschluss dieser Phase

- [ ] T005 Create code lists `BookStatus` (`code` enum `BookStatusCode` D/R/A/P/X with `criticality`) and `BookFormats` (`code` enum HC/PB/EB) per data-model.md §Codelisten in `db/schema.cds` (namespace `bookshop`)
- [ ] T006 Define entity `Books` in `db/schema.cds` with all elements per data-model.md: `Books.isbn`, `Books.title`, `Books.subtitle`, `Books.authors`, `Books.publisher`, `Books.genre`, `Books.language`, `Books.releaseDate`, `Books.pages`, `Books.format`, `Books.price`, `Books.currency`, `Books.stock`, `Books.blurb`, `Books.keywords`, `Books.status`, `Books.rejectionReason`, `Books.submittedBy`, `Books.lastEditedBy`, `Books.history`, `Books.orders`, calculated `Books.lowStock` and `Books.isRejected`; include `@assert.unique` on `Books.isbn` and `@assert.range` on `Books.price`, `Books.stock`, `Books.pages`
- [ ] T007 Define entities `BookAuthors` (`BookAuthors.book`, `BookAuthors.author`, `BookAuthors.position`, unique (book, author)) and `Authors` (`Authors.name`, `Authors.dateOfBirth`, `Authors.dateOfDeath` with `@assert` „Sterbedatum liegt vor Geburtsdatum“, `Authors.nationality`, `Authors.biography`, `Authors.books`) per data-model.md in `db/schema.cds`
- [ ] T008 Define entities `Genres` (`Genres.name`, `Genres.parent` with `@Core.Immutable`, `Genres.fullName`, `Genres.children`, `Genres.ancestors`, `Genres.editors`, `Genres.books`), `GenreAncestors` (`GenreAncestors.genre`, `GenreAncestors.ancestor`), `EditorGenres` (`EditorGenres.user`, `EditorGenres.genre`, unique (user, genre)) and `Publishers` (`Publishers.name`, unique) per data-model.md in `db/schema.cds`
- [ ] T009 Define entities `StatusHistory` (`StatusHistory.book`, `StatusHistory.fromStatus`, `StatusHistory.toStatus`, `StatusHistory.changedAt`, `StatusHistory.changedBy`, `StatusHistory.comment`) and `Orders` (`Orders.book`, `Orders.quantity` ≥ 1, `Orders.price`, `Orders.currency`, `Orders.customer`, `Orders.orderedAt`) per data-model.md in `db/schema.cds`; run `cds compile db` without errors
- [ ] T010 [P] Create minimal reference CSVs (status/format code lists incl. German texts, currencies EUR, languages de/en/sv, genres Belletristik > Krimi > Skandinavien and Sachbuch > Geschichte incl. matching `GenreAncestors`, `EditorGenres` alice/bob/david per contracts/authorization.md) in `db/data/bookshop-BookStatus.csv`, `db/data/bookshop-BookStatus.texts.csv`, `db/data/bookshop-BookFormats.csv`, `db/data/bookshop-Genres.csv`, `db/data/bookshop-GenreAncestors.csv`, `db/data/bookshop-EditorGenres.csv`, `db/data/sap.common-Languages.csv`, `db/data/sap.common-Currencies.csv`
- [ ] T011 Configure mocked authentication in profile `[development]` with users alice, bob, clara, david, erik, frida, karl and CAP roles per contracts/authorization.md (disable default mock users with `"*": false`), `[production]` auth `xsuaa`, and `cds.fiori.draft_lock_timeout` default in `package.json`
- [ ] T012 [P] Implement pure date helper `calendar.today(now, timeZone = 'Europe/Berlin')` and `calendar.isDue(releaseDate, now)` (research.md R-07) in `srv/domain/calendar.js` with unit tests in `test/unit/calendar.test.js` (DST boundaries, 23:59/00:00 Berlin vs. UTC)
- [ ] T013 Implement `lifecycle.recordTransition(tx, bookID, from, to, user, comment)` writing `StatusHistory.changedAt`, `StatusHistory.changedBy` (user ID or `System`) and `StatusHistory.comment` (data-model.md) in `srv/lifecycle.js`
- [ ] T014 [P] Create German message bundle with all texts from contracts/services.md and overrides `INVALID_FLOW_TRANSITION_SINGLE`, `INVALID_FLOW_TRANSITION_MULTI` („Aktion im aktuellen Status nicht erlaubt“) and `DRAFT_LOCKED_BY_ANOTHER_USER` („Buch wird gerade von {0} bearbeitet“) (research.md R-03, R-05) in `app/_i18n/messages_de.properties` and `app/_i18n/messages.properties`; set default locale `de`
- [ ] T015 Create test support: `cds.test()` bootstrap (in-memory SQLite), HTTP client per mock user (Basic-Auth), helpers `givenBook(name, {status, genre, releaseDate, …})`, `expectRejected(promise, message)` and injectable clock in `test/support/setup.js`, `test/support/users.js`, `test/support/fixtures.js`
- [ ] T016 [P] Implement behaviour-coverage report: parse `test/features/*.feature` with `@cucumber/gherkin`, map scenario titles to jest-cucumber results from `test/reports/jest.json`, write `test/reports/behaviour.json` (tag → status), exit ≠ 0 if any scenario is missing, failing or tagged `@wip` (research.md R-15) in `test/behaviour-coverage.js`
- [ ] T017 Spike (research.md R-04): verify `@restrict where` with nested `exists` path via `Books.genre` → `Genres.ancestors` → `GenreAncestors.ancestor` → `Genres.editors` (`EditorGenres.user = $user`) on `@cap-js/sqlite` with a throwaway service; record result and, if unsupported, the flat fallback view `EditorGenreScopes` decision in `specs/001-book-catalog-approval/research.md` (R-04)

**Checkpoint**: Modell kompiliert, Mock-User melden sich an, `npm test` läuft (noch ohne Szenarien), Coverage-Skript meldet alle Szenarien als offen

---

## Phase 3: User Story 1 – Redakteur erfasst Bücher und Autoren und reicht sie ein (Priority: P1) 🎯 MVP

**Goal**: Redakteure legen Autoren und Bücher in ihren Genres als Entwurf an, bearbeiten sie mit Sperre und reichen vollständige Entwürfe ein.

**Independent Test**: `@EDIT-001` … `@EDIT-013` in `test/features/buch-erfassung.feature` grün; manuell Quickstart-Szenarien 3 und 4.

### Tests for User Story 1 ⚠️

- [ ] T018 [US1] Write step definitions for all scenarios of `test/features/buch-erfassung.feature` (`@EDIT-001`–`@EDIT-013`) against `EditorialService` in `test/steps/buch-erfassung.steps.js`; run and confirm they fail
- [ ] T019 [P] [US1] Write unit tests for ISBN normalization/check digit (`12345`, `978-3-16-148410-1`, valid ISBN with hyphens/spaces) and `missingFields` (pages > 0 unless format EB) in `test/unit/books.test.js`

### Implementation for User Story 1

- [ ] T020 [P] [US1] Implement pure domain functions `books.normalizeIsbn()`, `books.validateIsbn()` (data-model.md `Books.isbn`), `books.missingFields(book)` (submission-required fields per data-model.md `Books.title`, `Books.authors`, `Books.publisher`, `Books.genre`, `Books.language`, `Books.releaseDate`, `Books.pages`, `Books.format`, `Books.price`, `Books.currency`, `Books.blurb`; narrowing: `Books.pages` > 0 except format EB) in `srv/domain/books.js`
- [ ] T021 [US1] Define `EditorialService` (`@requires: 'Editor'`) with draft-enabled `Books` (incl. `authors` ordered by `BookAuthors.position`, read-only `history`), draft-enabled `Authors`, scoped `Genres` value help, read-only `Publishers`, `Languages`, `BookFormats`, `Currencies`; `@restrict` genre scope per spike result (T017) and element `isMine` (contracts/services.md) in `srv/editorial-service.cds`
- [ ] T022 [US1] Annotate `EditorialService.Books` with `@flow.status: status` and action `submit` `@from: #Draft @to: #InReview`; `@Capabilities.DeleteRestrictions.Deletable: false` in `srv/flows.cds`
- [ ] T023 [US1] Implement handlers in `srv/editorial-service.js`: before `SAVE` normalize/validate `Books.isbn`, set `Books.lastEditedBy`, reject genre outside scope („Keine Berechtigung für dieses Genre“); before `EDIT`/`UPDATE` reject non-draft („Nur Entwürfe können bearbeitet werden“); before `submit` reject `missingFields` („Pflichtfeld fehlt: <Feld>“); after `submit` set `Books.submittedBy`, clear `Books.rejectionReason`, call `lifecycle.recordTransition`; before `DELETE` on `Books` reject („Bücher können nicht gelöscht werden“); before `DELETE` on `Authors` with assigned `Authors.books` reject („Autor ist Büchern zugeordnet“)
- [ ] T024 [US1] Verify draft lock message for `@EDIT-013` (david opens draft locked by alice) uses override from `app/_i18n/messages_de.properties`; adjust `{0}` placeholder mapping if the runtime passes a different argument
- [ ] T025 [US1] Generate Fiori Elements V4 List Report/Object Page app `editorial` on `EditorialService.Books` via fiori-mcp `generate_fiori_app_cap` in `app/editorial/`; add UI annotations (LineItem, SelectionFields, HeaderInfo, Facets „Metadaten“, „Autoren“, „Statushistorie“, `submit` action button) in `app/editorial/annotations.cds`
- [ ] T026 [P] [US1] Generate Fiori Elements V4 app `authors` on `EditorialService.Authors` via fiori-mcp in `app/authors/` with UI annotations in `app/authors/annotations.cds`
- [ ] T027 [US1] Run `test/steps/buch-erfassung.steps.js` until all `@EDIT-*` scenarios pass, then remove `@wip` from `test/features/buch-erfassung.feature`

**Checkpoint**: Redakteure können Bücher anlegen, bearbeiten und einreichen

---

## Phase 4: User Story 2 – Lektor prüft Bücher nach dem Vier-Augen-Prinzip (Priority: P1)

**Goal**: Lektoren sehen alle Bücher in Prüfung, geben frei oder weisen mit Begründung zurück; eigene Bücher können nicht freigegeben werden.

**Independent Test**: `@REVIEW-001` … `@REVIEW-010` in `test/features/redaktionelle-pruefung.feature` grün; Quickstart-Szenarien 5 und 6.

### Tests for User Story 2 ⚠️

- [ ] T028 [US2] Write step definitions for `@REVIEW-001`–`@REVIEW-010` against `ReviewService` (and `EditorialService` for `@REVIEW-005`) in `test/steps/redaktionelle-pruefung.steps.js`; confirm they fail
- [ ] T029 [P] [US2] Write unit tests for `books.violatesFourEyes(book, user)` in `test/unit/books.test.js`

### Implementation for User Story 2

- [ ] T030 [P] [US2] Implement `books.violatesFourEyes(book, user)` using `Books.submittedBy` and `Books.lastEditedBy` (data-model.md) in `srv/domain/books.js`
- [ ] T031 [US2] Define `ReviewService` (`@requires: 'Reviewer'`) with read-only `Books where status.code = 'R'` incl. `authors`, `history`, calculated `canApprove` (research.md R-09) in `srv/review-service.cds`
- [ ] T032 [US2] Annotate `ReviewService.Books` with `@flow.status`, `approve` `@from: #InReview @to: #Approved` plus `@Core.OperationAvailable: (:in.canApprove)`, `reject(reason)` `@from: #InReview @to: #Draft` in `srv/flows.cds`
- [ ] T033 [US2] Implement handlers in `srv/review-service.js`: before `approve` reject four-eyes violation („Vier-Augen-Prinzip: eigene Bücher können nicht freigegeben werden“); before `reject` require `reason` („Begründung erforderlich“); after `reject` set `Books.rejectionReason` and record transition with `StatusHistory.comment`; after `approve` record transition; reject all writes on `Books` („Keine Berechtigung“)
- [ ] T034 [US2] Generate Fiori Elements V4 app `review` on `ReviewService.Books` via fiori-mcp in `app/review/` with UI annotations (actions `approve`, `reject` with parameter dialog, Facets „Metadaten“, „Autoren“, „Statushistorie“) in `app/review/annotations.cds`
- [ ] T035 [US2] Run `test/steps/redaktionelle-pruefung.steps.js` until all `@REVIEW-*` scenarios pass, then remove `@wip` from `test/features/redaktionelle-pruefung.feature`

**Checkpoint**: Einreichen → Freigeben/Zurückweisen funktioniert Ende-zu-Ende

---

## Phase 5: User Story 3 – Lebenszyklus und Statushistorie (Priority: P1)

**Goal**: Automatische Veröffentlichung am Erscheinungsdatum, Feldsperren nach Status, Archivierung, Löschverbot, chronologische Historie.

**Independent Test**: `@LIFE-001` … `@LIFE-009` in `test/features/lebenszyklus.feature` grün.

### Tests for User Story 3 ⚠️

- [ ] T036 [US3] Write step definitions for `@LIFE-001`–`@LIFE-009` (inject clock for `@LIFE-002`) in `test/steps/lebenszyklus.steps.js`; confirm they fail

### Implementation for User Story 3

- [ ] T037 [US3] Implement `lifecycle.publishDueBooks(now)` (A → P for `Books.releaseDate` ≤ `calendar.today(now)`, history with `System`) and register `cds.spawn({ every: 5 min, user: cds.User.privileged })` on `cds.on('served')` in `srv/lifecycle.js` and `srv/server.js`
- [ ] T038 [US3] Call `lifecycle.publishDueBooks(new Date())` after `approve` for immediate publication (`@LIFE-003`) in `srv/review-service.js`
- [ ] T039 [P] [US3] Implement `books.lockedFieldChanges(book, changes)` returning the rejection message per status (P: only `Books.price`, `Books.currency`, `Books.stock` changeable; X: „Archivierte Bücher können nicht geändert werden“; else „Bibliografische Daten veröffentlichter Bücher sind gesperrt“) in `srv/domain/books.js` with unit tests in `test/unit/books.test.js`
- [ ] T040 [US3] Define `AdminService` (`@requires: 'Admin'`) with read-only `Books` (all status, incl. `history`), `@flow.status` and action `archive` `@from: #Published @to: #Archived` in `srv/admin-service.cds` and `srv/flows.cds`
- [ ] T041 [US3] Implement handlers in `srv/admin-service.js`: after `archive` record transition; before `UPDATE`/`DELETE` on `Books` reject via `books.lockedFieldChanges` / „Bücher können nicht gelöscht werden“; apply the same `lockedFieldChanges` check to `EditorialService` `EDIT` of published books in `srv/editorial-service.js`
- [ ] T042 [US3] Generate Fiori Elements V4 app `admin` on `AdminService.Books` via fiori-mcp in `app/admin/` with UI annotations (action `archive`, Facets incl. „Statushistorie“ sorted by `StatusHistory.changedAt`) in `app/admin/annotations.cds`
- [ ] T043 [US3] Run `test/steps/lebenszyklus.steps.js` until all `@LIFE-*` scenarios pass (incl. `@LIFE-001`, `@LIFE-004` for erik once US5 exists – mark dependency in step file if run earlier), then remove `@wip` from `test/features/lebenszyklus.feature`

**Checkpoint**: Vollständiger Lebenszyklus D → R → A → P → X mit Historie

---

## Phase 6: User Story 7 – Serverseitige Durchsetzung der Berechtigungen (Priority: P1)

**Goal**: Rollen-, Status- und Genre-Regeln greifen auch bei direkten Aufrufen; Sichtbarkeit je Rolle (FR-028a).

**Independent Test**: `@AUTH-001` … `@AUTH-005` in `test/features/berechtigungen.feature` grün.

### Tests for User Story 7 ⚠️

- [ ] T044 [US7] Write step definitions for `@AUTH-001`–`@AUTH-005` (direct OData calls per user, verify unchanged data and `StatusHistory`) in `test/steps/berechtigungen.steps.js`; confirm they fail

### Implementation for User Story 7

- [ ] T045 [US7] Review and complete `@requires`/`@restrict` of all services against the visibility and action matrices in contracts/authorization.md (anonymous → 401, not visible → 404 „Buch nicht gefunden“) in `srv/catalog-service.cds`, `srv/editorial-service.cds`, `srv/review-service.cds`, `srv/sales-service.cds`, `srv/admin-service.cds` (create minimal `CatalogService`/`SalesService` stubs with their `Books` projections if US4/US5 are not yet implemented)
- [ ] T046 [US7] Ensure rejected calls leave data and history unchanged (no partial writes in `order`, `submit`, `approve`, `archive` handlers) in `srv/*-service.js`
- [ ] T047 [US7] Run `test/steps/berechtigungen.steps.js` until all `@AUTH-*` scenarios pass, then remove `@wip` from `test/features/berechtigungen.feature`

**Checkpoint**: Alle P1-Stories fertig – MVP vorführbar (Redaktion + Lektorat + Admin-Archiv)

---

## Phase 7: User Story 4 – Kunde sucht und bestellt Bücher (Priority: P2)

**Goal**: Kunden sehen nur veröffentlichte Bücher, suchen/filtern und bestellen; Bestand wird korrekt reduziert.

**Independent Test**: `@SHOP-001` … `@SHOP-009` in `test/features/katalog-und-bestellung.feature` grün; Quickstart-Szenario 1.

### Tests for User Story 4 ⚠️

- [ ] T048 [US4] Write step definitions for `@SHOP-001`–`@SHOP-009` (parallel orders for `@SHOP-009` via `Promise.all`) in `test/steps/katalog-und-bestellung.steps.js`; confirm they fail
- [ ] T049 [P] [US4] Write unit tests for `orders.validateQuantity()` in `test/unit/orders.test.js`

### Implementation for User Story 4

- [ ] T050 [P] [US4] Implement `orders.validateQuantity(quantity)` per data-model.md `Orders.quantity` („Menge muss mindestens 1 sein“) in `srv/domain/orders.js`
- [ ] T051 [US4] Define `CatalogService` (`@requires: 'Customer'`) with read-only `Books where status.code = 'P'` (without internal fields), `genreScope` association on `GenreAncestors` for subgenre filtering, `@cds.search` on `Books.title`, `Books.subtitle`, `Books.keywords` and author names, read-only value-help entities in `srv/catalog-service.cds`
- [ ] T052 [US4] Annotate `CatalogService.Books` with `@flow.status` and action `order(quantity: Integer)` `@from: #Published` in `srv/flows.cds`
- [ ] T053 [US4] Implement `order` handler in `srv/catalog-service.js`: validate quantity, atomic `UPDATE Books SET stock = stock - :q WHERE ID = :id AND stock >= :q` on `Books.stock` („Nicht genügend Bestand“ if 0 rows), insert `Orders` with `Orders.price`, `Orders.currency` copied from book, `Orders.customer = $user`, `Orders.orderedAt = now` (data-model.md)
- [ ] T054 [US4] Generate Fiori Elements V4 app `shop` on `CatalogService.Books` via fiori-mcp in `app/shop/`; annotations in `app/shop/annotations.cds`: SelectionFields genre (`genreScope/ancestor_ID`), author (`authors/author_ID`), language, price (range), format; `order` action with quantity dialog; if the 1:n genre filter is not offered by FE, implement the before-`READ` fallback from research.md R-06 in `srv/catalog-service.js`
- [ ] T055 [US4] Run `test/steps/katalog-und-bestellung.steps.js` until all `@SHOP-*` scenarios pass, then remove `@wip` from `test/features/katalog-und-bestellung.feature`

**Checkpoint**: Kunden-Shop funktioniert unabhängig von den internen Apps

---

## Phase 8: User Story 5 – Vertrieb pflegt Preise und Bestand und sieht Bestellungen (Priority: P2)

**Goal**: Vertrieb ändert Preis/Bestand veröffentlichter Bücher und sieht alle Bestellungen.

**Independent Test**: `@SALES-001` … `@SALES-007` in `test/features/vertrieb.feature` grün; Quickstart-Szenario 7.

### Tests for User Story 5 ⚠️

- [ ] T056 [US5] Write step definitions for `@SALES-001`–`@SALES-007` in `test/steps/vertrieb.steps.js`; confirm they fail

### Implementation for User Story 5

- [ ] T057 [US5] Define `SalesService` (`@requires: 'Sales'`) with draft-enabled `Books where status.code in ('P','X')` (all fields `@readonly` except `Books.price`, `Books.currency`, `Books.stock`), association `orders`, read-only `Orders` in `srv/sales-service.cds`
- [ ] T058 [US5] Implement handlers in `srv/sales-service.js`: before `UPDATE`/`SAVE` reject via `books.lockedFieldChanges` and range violations on `Books.price`/`Books.stock` with messages from `@SALES-004`; before `DELETE` reject („Bücher können nicht gelöscht werden“)
- [ ] T059 [US5] Generate Fiori Elements V4 app `sales` on `SalesService.Books` via fiori-mcp in `app/sales/` with annotations (Facets „Metadaten“, „Autoren“, „Statushistorie“, „Bestellungen“; editable price/stock) in `app/sales/annotations.cds`; add list page for `SalesService.Orders` as second List Report route or Object Page table per fiori-mcp functionality
- [ ] T060 [US5] Run `test/steps/vertrieb.steps.js` until all `@SALES-*` scenarios pass, then remove `@wip` from `test/features/vertrieb.feature`

**Checkpoint**: Vertrieb arbeitsfähig; Preisänderungen wirken nicht auf Bestellungen

---

## Phase 9: User Story 6 – Rollenspezifische Arbeitslisten und Detailansicht (Priority: P2)

**Goal**: Startlisten mit Standardfilter, Statusfarben, Markierungen, Detailabschnitte und Aktionen nur bei Erlaubnis.

**Independent Test**: `@LIST-001` … `@LIST-007` in `test/features/arbeitslisten.feature` grün (Service-Level über `$metadata`-Annotationen und Daten); visuelle Prüfung per Playwright-MCP.

### Tests for User Story 6 ⚠️

- [ ] T061 [US6] Write step definitions for `@LIST-001`–`@LIST-007` verifying annotations from `$metadata` (`Common.FilterDefaultValue`, `UI.SelectionVariant`, `Criticality`, `UI.Facets`, `Core.OperationAvailable`) combined with per-user data (`isMine`, `isRejected`, `lowStock`, `canApprove`) in `test/steps/arbeitslisten.steps.js`; confirm they fail

### Implementation for User Story 6

- [ ] T062 [P] [US6] Add start-list defaults (FR-030): editorial `status_code = 'D'` + `isMine = true`; review (service filter); sales default `UI.SelectionVariant` stock > 0; admin unfiltered; shop (service filter) in `app/editorial/annotations.cds`, `app/sales/annotations.cds`, `app/admin/annotations.cds`
- [ ] T063 [P] [US6] Add status criticality (`BookStatus.criticality` per data-model.md §Codelisten) to status columns/header in all book apps and rejected marker on `Books.isRejected` in `app/editorial/annotations.cds`, `app/review/annotations.cds`, `app/sales/annotations.cds`, `app/admin/annotations.cds`
- [ ] T064 [P] [US6] Add low-stock indicator on `Books.lowStock` (data-model.md) with criticality in `app/sales/annotations.cds` and `app/admin/annotations.cds`
- [ ] T065 [US6] Verify facets per app (Bestellungen only in sales) and action availability for `@LIST-006` examples; fix annotations in `app/*/annotations.cds`
- [ ] T066 [US6] Run `test/steps/arbeitslisten.steps.js` until all `@LIST-*` scenarios pass, verify UI once via Playwright-MCP, then remove `@wip` from `test/features/arbeitslisten.feature`

**Checkpoint**: Jede Rolle findet ihre Aufgaben ohne manuelles Filtern (SC-004)

---

## Phase 10: User Story 9 – Demo-Benutzer und Beispieldaten (Priority: P2)

**Goal**: Realistische Beispieldaten und Demo-Benutzer für die Vorführung, lokale Launchpad-Sandbox.

**Independent Test**: `@DEMO-001` … `@DEMO-004` in `test/features/demo.feature` grün; Quickstart-Szenario 9 in < 5 Minuten.

### Tests for User Story 9 ⚠️

- [ ] T067 [US9] Write step definitions for `@DEMO-001`–`@DEMO-004` (read mock-user config, count sample data, full run-through) in `test/steps/demo.steps.js`; confirm they fail

### Implementation for User Story 9

- [ ] T068 [P] [US9] Extend genre hierarchy (≥ 3 levels) with consistent `Genres.fullName` and `GenreAncestors` closure rows in `db/data/bookshop-Genres.csv` and `db/data/bookshop-GenreAncestors.csv`
- [ ] T069 [P] [US9] Create ≥ 15 authors (incl. „Lena Berg“) with valid `Authors.dateOfBirth`/`Authors.dateOfDeath` in `db/data/bookshop-Authors.csv` and publishers in `db/data/bookshop-Publishers.csv`
- [ ] T070 [US9] Create ≥ 30 books in all 5 status with valid `Books.isbn` check digits, `BookAuthors.position` (≥ 1 multi-author book), special cases from data-model.md §Beispieldaten (future-dated approved book, rejected book with `Books.rejectionReason`, published book with `Books.stock` ≤ 5, book in review with `Books.submittedBy = david`) and matching `StatusHistory` rows in `db/data/bookshop-Books.csv`, `db/data/bookshop-BookAuthors.csv`, `db/data/bookshop-StatusHistory.csv`
- [ ] T071 [P] [US9] Create sample orders for published books in `db/data/bookshop-Orders.csv`
- [ ] T072 [US9] Create local Fiori launchpad sandbox with one tile per app (shop, editorial, authors, review, sales, admin, genres, publishers, languages) in `app/launchpage.html`
- [ ] T073 [US9] Run `test/steps/demo.steps.js` until all `@DEMO-*` scenarios pass, then remove `@wip` from `test/features/demo.feature`

**Checkpoint**: Demo vollständig lokal vorführbar

---

## Phase 11: User Story 8 – Administrator pflegt Stammdaten und Genre-Zuordnungen (Priority: P3)

**Goal**: Admin pflegt Genres (hierarchisch), Verlage, Sprachen und Redakteur-Genre-Zuordnungen; verwendete Stammdaten sind löschgeschützt.

**Independent Test**: `@ADMIN-001` … `@ADMIN-007` in `test/features/administration.feature` grün; Quickstart-Szenario 8.

### Tests for User Story 8 ⚠️

- [ ] T074 [US8] Write step definitions for `@ADMIN-001`–`@ADMIN-007` in `test/steps/administration.steps.js`; confirm they fail

### Implementation for User Story 8

- [ ] T075 [P] [US8] Implement pure `genres.fullNameOf(parent, name)` and `genres.ancestorRows(genreID, parentAncestors)` for `Genres.fullName` and `GenreAncestors` (data-model.md) in `srv/domain/genres.js` with unit tests in `test/unit/genres.test.js`
- [ ] T076 [US8] Extend `AdminService` with draft-enabled `Genres` (composition `editors` → `EditorGenres.user`, `EditorGenres.genre`), `Publishers`, `Languages` (CRUD) in `srv/admin-service.cds`
- [ ] T077 [US8] Implement handlers in `srv/admin-service.js`: after `CREATE` of `Genres` compute `Genres.fullName` and insert `GenreAncestors`; before `DELETE` reject used `Genres.books` („Genre wird noch verwendet“), used `Publishers`/`Languages`
- [ ] T078 [P] [US8] Generate Fiori Elements V4 apps `genres` (with `editors` table), `publishers`, `languages` on `AdminService` via fiori-mcp in `app/genres/`, `app/publishers/`, `app/languages/` with annotations in their `annotations.cds`
- [ ] T079 [US8] Run `test/steps/administration.steps.js` until all `@ADMIN-*` scenarios pass, then remove `@wip` from `test/features/administration.feature`

**Checkpoint**: Alle User Stories implementiert

---

## Phase 12: Polish, BTP-Readiness & Quality Gates

**Purpose**: MTA/XSUAA, Linting, Coverage, Dokumentation

- [ ] T080 Add deployment artifacts with `cds add hana,xsuaa,html5-repo,approuter,mta` (HANA only in `[production]`) producing `mta.yaml`, `app/router/xs-app.json`, `app/router/package.json` and HTML5 modules for all apps
- [ ] T081 Regenerate `xs-security.json` via `cds compile srv --to xsuaa` and add role-collections `Bookshop_Customer`, `Bookshop_Editor`, `Bookshop_Reviewer`, `Bookshop_Sales`, `Bookshop_Admin` per contracts/authorization.md in `xs-security.json`
- [ ] T082 [P] Add FLP inbounds (`crossNavigation`) for Work-Zone readiness in every `app/*/webapp/manifest.json`
- [ ] T083 [P] Run ui5-MCP `run_ui5_linter` and `run_manifest_validation` for every app in `app/*/` and fix findings
- [ ] T084 Run `npm run lint` and fix all `cds lint`/ESLint findings across `db/`, `srv/`, `test/`
- [ ] T085 Run `npm run test:coverage`; ensure 71/71 scenarios green and no `@wip` left in `test/features/*.feature`, report in `test/reports/behaviour.json`
- [ ] T086 Run `mbt build` to validate `mta.yaml` produces `mta_archives/bookshop_*.mtar`
- [ ] T087 [P] Write `README.md` (start, mock users, apps, tests, deployment) referencing `specs/001-book-catalog-approval/quickstart.md`
- [ ] T088 Execute manual validation table of `specs/001-book-catalog-approval/quickstart.md` with each mock user (Playwright-MCP for UI checks) and record results in the PR description

---

## Dependencies & Execution Order

### Phase Dependencies

- **Setup (Phase 1)** → **Foundational (Phase 2)** → blockiert alle Stories
- **User Stories (Phase 3–11)**: nach Phase 2; empfohlen in Prioritätsreihenfolge
- **Polish (Phase 12)**: nach allen gewünschten Stories

### User Story Dependencies

| Story | Hängt ab von | Grund |
|---|---|---|
| US1 (P1) | Phase 2 | – |
| US2 (P1) | US1 | Bücher müssen eingereicht werden können (Testdaten können per Fixture gesetzt werden; Aktion `submit` für `@REVIEW-005`/`@REVIEW-007`) |
| US3 (P1) | US2 | `approve` löst Veröffentlichung aus (`@LIFE-003`); `@LIFE-004` (erik) nutzt `SalesService` aus US5 bzw. Stub aus T045 |
| US7 (P1) | US1, US2, US3 | prüft Regeln aller vorhandenen Services; legt Stubs für Catalog/Sales an |
| US4 (P2) | Phase 2 (+ T045-Stub) | unabhängig von Redaktion – Testdaten per Fixture |
| US5 (P2) | Phase 2, US4 (`Orders` für `@SALES-002`, `@SALES-006`) | |
| US6 (P2) | US1, US2, US3, US4, US5 | annotiert alle Apps |
| US9 (P2) | alle Services (Durchlauf `@DEMO-004`) | |
| US8 (P3) | Phase 2 | unabhängig; `@ADMIN-004/005` nutzen EditorialService aus US1 |

### Within Each User Story

- Step-Definitionen zuerst (müssen fehlschlagen) → reine Domänenfunktionen → CDS-Service → Flows → Handler → Fiori-App/Annotationen → Szenarien grün → `@wip` entfernen

### Parallel Opportunities

- Phase 1: T003, T004
- Phase 2: T010, T012, T014, T016 parallel zu T005–T009
- In jeder Story: Unit-Tests und reine Domänenfunktionen ([P]) parallel zu Step-Definitionen
- US4 und US8 können nach Phase 2 parallel zu US1–US3 laufen
- Phase 12: T082, T083, T087

---

## Parallel Example: User Story 1

```bash
# Parallel nach T018:
Task: "Write unit tests for ISBN normalization/check digit in test/unit/books.test.js"      # T019
Task: "Implement books.normalizeIsbn/validateIsbn/missingFields in srv/domain/books.js"     # T020
Task: "Generate Fiori Elements app authors in app/authors/"                                # T026 (nach T021)
```

## Parallel Example: User Story 6

```bash
Task: "Start-list defaults in app/editorial|sales|admin/annotations.cds"   # T062
Task: "Status criticality in all book apps"                                # T063
Task: "Low-stock indicator in app/sales|admin/annotations.cds"             # T064
```

---

## Implementation Strategy

### MVP First (P1-Stories)

1. Phase 1 + Phase 2
2. US1 → einreichen funktioniert (**STOP & VALIDATE**: `@EDIT-*` grün, Quickstart 3–4)
3. US2 → US3 → US7: vollständiger redaktioneller Prozess mit serverseitiger Absicherung
4. Demo des MVP: Redaktion, Lektorat, Archivierung

### Incremental Delivery

1. MVP (US1, US2, US3, US7)
2. US4 Shop → US5 Vertrieb → US6 Arbeitslisten → US9 Demo-Daten
3. US8 Stammdaten-Apps
4. Phase 12: BTP-Readiness und Quality Gates – erst danach PR auf `main` (Constitution: keine `@wip`-Szenarien)

---

## Notes

- [P] = andere Dateien, keine offenen Abhängigkeiten
- Domänenfunktionen bleiben rein (kein `cds`/DB-Zugriff); Handler orchestrieren nur
- Nach jeder Story bzw. logischen Gruppe committen
- Abweichungen von MCP-Empfehlungen im PR begründen (Constitution)
