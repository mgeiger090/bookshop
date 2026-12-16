# Research: Buchkatalog-Verwaltung mit redaktionellem Freigabeprozess

Quellen: cds-mcp `search_docs` (capire), fiori-mcp `search_docs`, CAP 10.2 Runtime-Quellen
(`@sap/cds/_i18n/messages*.properties`), Constitution v1.1.0.

## R-01 Plattform, Versionen und Datenbank

- **Decision**: CAP Node.js mit `@sap/cds` 10.x / `@sap/cds-dk` 10.x, Node 24. Datenbank
  `@cap-js/sqlite` für Entwicklung und Tests (In-Memory); `@cap-js/hana` nur im Profil
  `[production]`. CSV-Daten nach CAP-Konvention getrennt: Referenz-/Stammdaten (Codelisten,
  Sprachen, Währungen, Länder, Genre-Hierarchie, Redakteur-Zuordnungen) in `db/data`, Demo-Daten
  (Bücher, Autoren, Verlage, Bestellungen, Historie) in `test/data`. `cds.requires.db.data`:
  `[development]` → `db/data` + `test/data`, `[test]` → nur `db/data`, `[production]` → nur
  `db/data`. Die Szenarien `@DEMO-002/003` laden `test/data` gezielt in ihre eigene In-Memory-DB
  (zu Beginn von T019 verifizieren, dass `cds.test` das Profil `test` aktiviert).
- **Rationale**: Vorgabe des Nutzers (CAP, SQLite) und der Constitution (SQLite lokal/Test, HANA
  Cloud produktiv). In-Memory-SQLite macht Tests deterministisch und isoliert (Constitution III).
- **Alternatives considered**: Persistente `db.sqlite`-Datei für `cds watch` – verworfen (KISS;
  Demo-Daten sollen bei jedem Start frisch sein). SQLite auch produktiv – auf BTP CF nicht möglich.

## R-02 Service-Schnitt: ein Service je Rolle

- **Decision**: `CatalogService` (Kunde), `EditorialService` (Redakteur), `ReviewService`
  (Lektor), `SalesService` (Vertrieb), `AdminService` (Administrator); jeweils `@requires` der Rolle.
- **Rationale**: Aktionen, editierbare Felder, Sichtbarkeit und Fiori-Startlisten lassen sich je
  Service rein deklarativ festlegen (FR-030, FR-034). Mehrfachrollen (david) nutzen mehrere Apps.
- **Alternatives considered**: Ein Service mit rollenabhängigen `@restrict`-Regeln und dynamischer
  Aktions-Verfügbarkeit – erfordert berechnete Rollen-Flags und Custom-UI-Logik.

## R-03 Lebenszyklus über CAP Status-Transition Flows

- **Decision**: `Books.status` als Assoziation auf Codeliste `BookStatuses` (enum `code`), annotiert
  mit `@flow.status`; Aktionen mit `@from`/`@to`:
  `submit` (D→R), `approve` (R→A), `reject` (R→D), `archive` (P→X), `order` (`@from: #Published`).
  Der Übergang A→P („Veröffentlichen“) ist keine Benutzeraktion, sondern läuft im System (R-07).
  Flow-Annotationen stehen je Service in dessen `*-service.cds` (keine gemeinsame Datei → parallele
  Entwicklung ohne Konflikte).
- **Rationale**: Generische Handler prüfen den Ausgangsstatus (409) und setzen den Zielstatus;
  Fiori erhält `Core.OperationAvailable` und `Common.SideEffects` automatisch (capire
  „Status-Transition Flows“). Erfüllt FR-010 ohne eigenen Code.
- **Einschränkungen (capire)**: Im Draft-Zustand sind Aktionen deaktiviert → `submit` nur auf aktiven
  Entwürfen (passt: erst speichern, dann einreichen). CRUD wird von Flows nicht eingeschränkt → R-05.
- **Fehlertext**: `INVALID_FLOW_TRANSITION_SINGLE`/`_MULTI` in `app/_i18n/messages_de.properties`
  auf „Aktion im aktuellen Status nicht erlaubt“ überschreiben (`@LIFE-007`, `@REVIEW-010`).
- **Alternatives considered**: Eigene before-Handler je Aktion mit Statusprüfung – mehr Code,
  manuelle `OperationAvailable`-Annotationen.

## R-04 Autorisierung: Rollen, Genre-Scope, Status-Sichtbarkeit

- **Decision**: CAP-Rollen `Customer`, `Editor`, `Reviewer`, `Sales`, `Admin`. Instanzbasiert:
  - Redakteur: `where: exists genre.ancestors[ancestor.editors[user = $user]]`-Semantik über
    Closure-Tabelle `GenreAncestors` (inkl. Selbstbezug) und `EditorGenres` (R-06). Zuordnungen in
    der DB, daher sofort wirksam (`@ADMIN-004`, `@ADMIN-005`).
  - Status-Sichtbarkeit (FR-028a): Projektionen mit festen `where`-Klauseln je Service
    (Catalog: `P`; Review: `R`; Sales: `P`,`X`); Admin ohne Filter.
  - Nicht sichtbare Instanzen → 404 („Buch nicht gefunden“) – CAP-Standardverhalten bei
    `@restrict.where` (capire „Instance-Based Access Control“).
- **Rationale**: Deklarativ (Constitution Tech-Konvention), serverseitig erzwungen (FR-028).
- **Offen zu verifizieren in der Implementierung (Spike-Task zuerst)**: verschachtelte
  `exists`-Pfade in `@restrict.where` mit `@cap-js/sqlite`. **Fallback**: flache Assoziation
  `Books.editorScope` (Mixin auf `EditorGenreScopes`-View aus Closure ⋈ EditorGenres) mit
  `where: editorScope.user = $user`.
- **Alternatives considered**: XSUAA-Attribut `genre` – verworfen, da Admin Zuordnungen zur Laufzeit
  pflegt und Untergenres sonst im Token stehen müssten.
- **Spike-Ergebnis (T022, 2026-12-16, `@sap/cds` 10.2.2, `@cap-js/sqlite` 3.1.3)**: verschachteltes
  `exists` funktioniert – kein Fallback nötig. Verwendete Bedingung:
  `@restrict: [{ grant: '*', to: 'Editor', where: 'exists genre.ancestors[exists ancestor.editors[user = $user]]' }]`.
  Geprüft mit und ohne `@odata.draft.enabled`: Liste enthält nur Bücher der zugeordneten Genres inkl.
  Untergenres; geänderte `EditorGenres` wirken ohne Neustart; Zugriff per Schlüssel außerhalb des
  Scopes → 404 („Buch nicht gefunden“ über Override `404` in `messages_de.properties`); `draftEdit`
  außerhalb des Scopes → 403 („Keine Berechtigung“ über Override `403`). Hinweis: Fehlt dem Benutzer
  die per `@requires` geforderte Rolle, liefert CAP außerhalb von `production` einen detaillierten
  englischen Text („User '…' is lacking required roles …“) statt des `403`-Overrides – relevant für
  `@AUTH-*`/„Keine Berechtigung“-Szenarien (Phase 11).

## R-05 Bearbeitung, Draft und Feldsperren

- **Decision**: `EditorialService.Books`, `EditorialService.Authors`, `SalesService.Books` und
  `AdminService.Genres` sind `@odata.draft.enabled`.
  - Bearbeitungssperre `@EDIT-013`: CAP-Draft-Lock (Standard, Timeout 15 min,
    `cds.fiori.draft_lock_timeout`); Text `DRAFT_LOCKED_BY_ANOTHER_USER` →
    „Buch wird gerade von {0} bearbeitet“ in `messages_de.properties`.
  - Editieren nur im Status Entwurf (`@EDIT-012`): before-`EDIT`/`UPDATE`-Handler im
    EditorialService → „Nur Entwürfe können bearbeitet werden“.
  - Vertrieb: nur `price`, `currency`, `stock` editierbar (`@readonly` auf allen übrigen Feldern im
    SalesService); zusätzlich before-`UPDATE`-Handler, der Änderungen an anderen Feldern mit
    „Bibliografische Daten veröffentlichter Bücher sind gesperrt“ bzw. bei Status X mit
    „Archivierte Bücher können nicht geändert werden“ ablehnt (`@LIFE-004`, `@LIFE-008`), da CAP
    `@readonly`-Felder sonst stillschweigend ignoriert.
  - Löschen (`@LIFE-009`): `@Capabilities.DeleteRestrictions.Deletable: false` (UI) und kein
    `DELETE`-Grant; before-`DELETE`-Handler liefert „Bücher können nicht gelöscht werden“.
- **Rationale**: Draft ist CAP/Fiori-Standard für Bearbeiten mit Sperre; Handler nur für fachliche
  Fehlermeldungen, die keine Annotation liefert.
- **Alternatives considered**: Optimistic Locking per ETag (`@odata.etag`) – erfüllt die
  Klarstellung (Sperre statt Konflikt) nicht.

## R-06 Genre-Hierarchie und Untergenre-Logik

- **Decision**: `Genres` mit `parent` (Assoziation) und gespeichertem `fullName`
  („Belletristik > Krimi > Skandinavien“); `parent` nach Anlage unveränderlich
  (`@Core.Immutable`). Closure-Tabelle `GenreAncestors(genre, ancestor)` inkl. Selbstbezug, gepflegt
  in einem after-`CREATE`-Handler des AdminService und per CSV für Beispieldaten.
  Kundenfilter „Genre inkl. Untergenres“ (`@SHOP-003`) über Filterfeld `genreScope/ancestor_ID`
  (1:n-Pfad → OData `any`).
- **Rationale**: Beliebige Tiefe (FR-006) mit einfachen, indexierbaren Joins; keine Rekursion zur
  Laufzeit. Unveränderlicher `parent` vermeidet Neuberechnung der Closure.
- **Fallback Kundenfilter**: Falls FE V4 das 1:n-Filterfeld nicht anbietet, before-`READ`-Handler im
  CatalogService, der `genre_ID = x` auf `genre_ID in (Unterbaum von x)` erweitert.
- **Alternatives considered**: CAP-Hierarchien (`@hierarchy`, Tree Table) – nur für Admin-UI
  nützlich, nicht für Berechtigungen; materialisierter Pfad mit `like` – in `@restrict` nicht
  korreliert ausdrückbar.

## R-07 Automatische Veröffentlichung (FR-014, `@LIFE-002`, `@LIFE-003`)

- **Decision**: Domänenfunktion `calendar.today(now, 'Europe/Berlin')` (reines JS über
  `Intl.DateTimeFormat`) und `lifecycle.publishDueBooks(now)`: setzt alle `A`-Bücher mit
  `releaseDate <= today` auf `P` und schreibt Historie mit Person „System“. Aufruf
  (a) periodisch via `cds.spawn({ every: 5 min, user: cds.User.privileged })` beim Server-Start,
  (b) unmittelbar nach `approve` (sofort veröffentlichen, `@LIFE-003`).
- **Rationale**: Erfüllt „≤ 15 min nach 00:00 Europe/Berlin“; `now` injizierbar → deterministisch
  testbar.
- **Alternatives considered**: Berechnung beim Lesen (virtueller Status) – Historie bräuchte dann
  Sonderlogik; BTP Job Scheduling Service – zusätzlicher Service (YAGNI).

## R-08 Statushistorie (FR-016)

- **Decision**: Komposition `Books.history` → `StatusChanges(fromStatus, toStatus, changedAt,
  changedBy, comment)`; geschrieben in after-Handlern der Flow-Aktionen und in R-07 über eine
  gemeinsame Funktion `lifecycle.recordTransition()`. Im UI lesend (`@readonly`).
- **Rationale**: Kommentar (Zurückweisungsgrund) und Person „System“ sind Pflicht – das
  Change-Tracking-Plugin (`@changelog`) bildet beides nicht ab.
- **Alternatives considered**: `@cap-js/change-tracking` – zeichnet Feldänderungen auf, nicht
  Übergänge mit Kommentar.

## R-09 Vier-Augen-Prinzip (FR-013)

- **Decision**: Felder `submittedBy` und `lastEditedBy` (eigene Felder, nicht `managed.modifiedBy`,
  da Flow-Aktionen von Lektoren `modifiedBy` überschreiben würden). `lastEditedBy` wird beim
  Speichern (Draft-Aktivierung) im EditorialService gesetzt, `submittedBy` bei `submit`.
  `ReviewService.Books` enthält berechnetes Element
  `canApprove = (coalesce(submittedBy, '') <> $user and coalesce(lastEditedBy, '') <> $user)`
  (`coalesce`, damit leere Felder nicht zu NULL → „nicht freigebbar“ führen); `approve` erhält zusätzlich
  `@Core.OperationAvailable: (:in.canApprove)` (UI, `@LIST-007`) und einen before-Handler mit
  Fehlertext „Vier-Augen-Prinzip: eigene Bücher können nicht freigegeben werden“ (Server).
- **Rationale**: UI-Steuerung deklarativ; Erzwingung serverseitig.
- **Alternatives considered**: Virtuelles Element in after-READ-Handler – mehr Code.

## R-10 Bestellung und Bestand (FR-021, FR-022, `@SHOP-009`)

- **Decision**: Gebundene Aktion `CatalogService.Books.order(quantity)` mit `@from: #Published`.
  Handler: `orders.validateQuantity()` (≥ 1), dann atomar
  `UPDATE Books SET stock = stock - :q WHERE ID = :id AND stock >= :q`; 0 betroffene Zeilen →
  „Nicht genügend Bestand“; danach `INSERT Orders` mit Preis/Währung zum Bestellzeitpunkt.
- **Rationale**: Bedingtes Update verhindert negative Bestände ohne Sperr-Logik.
- **Alternatives considered**: `SELECT … FOR UPDATE` – mehr Code, SQLite-Verhalten abweichend.

## R-11 Validierungen

- **Decision**: Deklarativ, wo möglich: `@mandatory` greift erst beim Einreichen – daher
  Pflichtfeldprüfung beim `submit` per Domänenfunktion `books.missingFields()`
  („Pflichtfeld fehlt: <Feld>“); `@assert.range` für `price > 0`, `stock >= 0`, `pages >= 0`;
  `@assert` (Constraint-Ausdruck) für „Sterbedatum liegt vor Geburtsdatum“; ISBN-Normalisierung und
  Prüfziffer per `books.normalizeIsbn()`/`books.validateIsbn()` im before-`SAVE`; Eindeutigkeit
  über `@assert.unique` mit Text „ISBN bereits vergeben“. Löschschutz Genres/Autoren über
  before-`DELETE`-Prüfung bzw. Assoziationsintegrität mit eigenen Texten.
- **Rationale**: Entwürfe dürfen unvollständig gespeichert werden; Vollständigkeit gilt erst bei
  Einreichung (FR-011).

## R-12 Fiori Elements Apps und UI-Steuerung

- **Decision**: 10 FE-V4-Apps, Floorplan List Report / Object Page (shop, editorial, authors,
  review, sales, orders, admin, genres, publishers, languages), generiert per fiori-mcp
  `generate_fiori_app_cap`, Anpassungen per fiori-mcp-Funktionalitäten bzw. Annotationen:
  - Startlisten (FR-030): Service-Projektionen + `@Common.FilterDefaultValue`
    (z. B. Redakteur: `status_code = 'D'`, `isMine = true`; Vertrieb: `status_code = 'P'` und `stock > 0` über
    `UI.SelectionVariant` als Default-Variante).
  - `isMine` als berechnetes Element `(createdBy = $user or lastEditedBy = $user)`.
  - Status-Farben (FR-031): `BookStatuses.criticality` (0 neutral, 2 kritisch, 5 Information,
    3 positiv, 1 negativ) + `Criticality`-Annotation; „zurückgewiesen“ über
    `isRejected = rejectionReason is not null` mit Criticality.
  - Niedriger Bestand (FR-032): berechnetes Element `lowStock = stock <= 5` + Criticality.
  - Detail-Abschnitte (FR-033): `UI.Facets` (Metadaten, Autoren, Statushistorie; Bestellungen nur
    im SalesService).
  - Suche (FR-020): `@cds.search` über Titel, Untertitel, Autorname, Schlagworte; Filter:
    Genre (inkl. Untergenres, R-06), Autor (`authors/author_ID`), Sprache, Preis (Bereich), Format.
  - Lokal: `app/launchpage.html` (FLP-Sandbox) mit Kacheln; Inbounds in jedem `manifest.json` für
    späteren Einsatz in SAP Build Work Zone.
- **Rationale**: Nutzerwunsch und Constitution V; Verhalten über Metadaten.
- **Alternatives considered**: Freestyle UI5 – verworfen (mehr Code).

## R-13 Authentifizierung lokal und auf BTP

- **Decision**: `cds.requires.auth` im Profil `[development]` = `mocked` mit Benutzern alice, bob,
  clara, david, erik, frida, karl (ohne Passwort) und Rollen gemäß FR-040; Profil `[production]` =
  `xsuaa`. `xs-security.json` per `cds add xsuaa` generiert und um Role-Collections
  `Bookshop_Customer`, `Bookshop_Editor`, `Bookshop_Reviewer`, `Bookshop_Sales`,
  `Bookshop_Admin` ergänzt; Scope-Namen = CAP-Rollennamen (capire-Vorgabe).
- **Rationale**: capire „Mock User Authentication“ und „Role Assignment with XSUAA“.

## R-14 MTA und Deployment-Vorbereitung

- **Decision**: `cds add mta,xsuaa,hana,html5-repo,approuter` (Standalone App Router in
  `app/router`). HTML5-Apps werden ins HTML5 Application Repository deployt.
- **Rationale**: Lauffähig ohne Work-Zone-Abonnement; Inbounds bleiben Work-Zone-kompatibel.
- **Alternatives considered**: Managed App Router + Work Zone – erfordert zusätzliche Subscription.

## R-15 Teststrategie und Behaviour-Coverage

- **Decision**: `jest` + `jest-cucumber`: je Feature-Datei eine Step-Datei in `test/steps/`
  (`loadFeature` + `defineFeature`), Server via `cds.test()` (In-Memory, ohne HTTP-Mocks). Steps
  rufen Services im Benutzerkontext auf (OData über `cds.test` HTTP-Client mit Basic-Auth der
  Mock-User) – damit werden `@restrict`, Draft und Flows realitätsnah geprüft. Zeitabhängige
  Szenarien injizieren `now`. Domänenfunktionen zusätzlich als Unit-Tests.
  `test/behaviour-coverage.js` liest Features (`@cucumber/gherkin`) und das Jest-JSON-Ergebnis und
  schreibt `test/reports/behaviour.json` (Tag → Status); Exit-Code ≠ 0 bei < 100 % oder `@wip`.
- **Rationale**: `cds.test` ist für Jest dokumentiert; `jest-cucumber` bindet Gherkin direkt.
- **Alternatives considered**: `@cucumber/cucumber` – `cds.test`-Hooks sind dort nicht dokumentiert.
