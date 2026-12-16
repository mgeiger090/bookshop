# Data Model: Buchkatalog-Verwaltung

Namespace `bookshop` (`db/schema.cds`). Wiederverwendung aus `@sap/cds/common`: `cuid`, `managed`,
`Currency`, `Language` (`sap.common.Languages`), `CodeList`. Benennung: Entitäten im Plural
(PascalCase), Elemente camelCase.

## Codelisten

### BookStatuses (`CodeList`)

| code | name (de) | criticality | Bedeutung |
|---|---|---|---|
| `D` | Entwurf | 0 (neutral) | Bearbeitbar durch Redakteur |
| `R` | In Prüfung | 2 (kritisch/orange) | Wartet auf Lektor |
| `A` | Freigegeben | 5 (Information/blau) | Wartet auf Erscheinungsdatum |
| `P` | Veröffentlicht | 3 (positiv/grün) | Für Kunden sichtbar und bestellbar |
| `X` | Archiviert | 1 (negativ/rot) | Unveränderlich, nicht bestellbar |

Typ `BookStatusCode : String(1) enum { Draft = 'D'; InReview = 'R'; Approved = 'A'; Published = 'P'; Archived = 'X' }`.

### BookFormats (`CodeList`)

`code` enum: `HC` Hardcover, `PB` Taschenbuch, `EB` E-Book.

## Entitäten

### Books (`cuid`, `managed`)

| Element | Typ | Regeln |
|---|---|---|
| `isbn` | `String(13)` | normalisiert (nur Ziffern), Prüfziffer gültig, `@assert.unique` („ISBN bereits vergeben“); Pflicht bei Einreichung |
| `title` | `String(200)` | Pflicht bei Einreichung; `@cds.search` |
| `subtitle` | `String(200)` | optional |
| `authors` | `Composition of many BookAuthors` | ≥ 1 bei Einreichung; Reihenfolge über `position` |
| `publisher` | `Association to Publishers` | Pflicht bei Einreichung |
| `genre` | `Association to Genres` | Pflicht bei Einreichung; muss im Genre-Scope des Redakteurs liegen |
| `language` | `Language` | Pflicht bei Einreichung |
| `releaseDate` | `Date` | Pflicht bei Einreichung |
| `pages` | `Integer` | `>= 0`; bei Einreichung `> 0` außer Format `EB` |
| `format` | `Association to BookFormats` | Pflicht bei Einreichung |
| `price` | `Decimal(9,2)` | `> 0` (`@assert.range`), Pflicht bei Einreichung |
| `currency` | `Currency` | Pflicht bei Einreichung; Default `EUR` |
| `stock` | `Integer default 0` | `>= 0`; wird durch Bestellungen atomar reduziert |
| `blurb` | `LargeString` | Klappentext; Pflicht bei Einreichung |
| `keywords` | `String(500)` | optional; `@cds.search` |
| `status` | `Association to BookStatuses default 'D'` | `@readonly`, `@flow.status` (in Services) |
| `rejectionReason` | `String(1000)` | gesetzt bei `reject`, geleert bei `submit`; `@readonly` |
| `submittedBy` | `String(255)` | gesetzt bei `submit`; `@readonly` |
| `lastEditedBy` | `String(255)` | gesetzt beim Speichern eines Entwurfs; `@readonly` |
| `history` | `Composition of many StatusChanges` | `@readonly` |
| `orders` | `Association to many Orders` | nur im SalesService exponiert |
| `lowStock` | `Boolean = stock <= 5` | berechnet (on-read), FR-032 |
| `isRejected` | `Boolean = rejectionReason is not null` | berechnet, FR-031 |

`managed.createdBy` = „angelegt von“. Service-spezifisch berechnete Elemente (mit `$user`):
`isMine` (EditorialService) und `canApprove` (ReviewService), siehe [contracts/services.md](./contracts/services.md).

### BookAuthors (`cuid`)

| Element | Typ | Regeln |
|---|---|---|
| `book` | `Association to Books` | Parent der Komposition |
| `author` | `Association to Authors` | Pflicht |
| `position` | `Integer` | 1 = Hauptautor; Sortierung `position asc` (FR-004) |

Eindeutig: (`book`, `author`) via `@assert.unique`.

### Authors (`cuid`, `managed`)

| Element | Typ | Regeln |
|---|---|---|
| `name` | `String(200)` | Pflicht |
| `dateOfBirth` | `Date` | Pflicht |
| `dateOfDeath` | `Date` | optional; `@assert`: nicht vor `dateOfBirth` („Sterbedatum liegt vor Geburtsdatum“) |
| `nationality` | `Country` | Pflicht |
| `biography` | `LargeString` | optional |
| `books` | `Association to many BookAuthors on books.author = $self` | Löschen verboten, wenn nicht leer („Autor ist Büchern zugeordnet“) |

### Genres (`cuid`)

| Element | Typ | Regeln |
|---|---|---|
| `name` | `String(100)` | Pflicht |
| `parent` | `Association to Genres` | optional; nach Anlage unveränderlich (`@Core.Immutable`) |
| `fullName` | `String(500)` | „Belletristik > Krimi > Skandinavien“; beim Anlegen berechnet, `@readonly` |
| `children` | `Association to many Genres on children.parent = $self` | |
| `ancestors` | `Association to many GenreAncestors on ancestors.genre = $self` | Closure inkl. Selbstbezug |
| `editors` | `Composition of many EditorGenres on editors.genre = $self` | Redakteur-Zuordnungen |
| `books` | `Association to many Books on books.genre = $self` | Löschen verboten, wenn nicht leer („Genre wird noch verwendet“) |

### GenreAncestors

| Element | Typ | Regeln |
|---|---|---|
| `genre` | `Association to Genres` (key) | |
| `ancestor` | `Association to Genres` (key) | jedes Genre ist sein eigener Vorfahr |

Gepflegt beim Anlegen eines Genres (Vorfahren des Parents + Selbstbezug); als CSV für Beispieldaten.

### EditorGenres (`cuid`)

| Element | Typ | Regeln |
|---|---|---|
| `user` | `String(255)` | Benutzer-ID (z. B. `alice`); Pflicht |
| `genre` | `Association to Genres` | Pflicht; gilt inkl. aller Untergenres |

Eindeutig: (`user`, `genre`). Änderungen wirken sofort (`@ADMIN-004`, `@ADMIN-005`).

### Publishers (`cuid`)

`name : String(200)` (Pflicht, eindeutig). Löschen verboten, wenn Bücher zugeordnet.

### Sprachen

`sap.common.Languages` (aus `@sap/cds/common`), im AdminService pflegbar; Löschen verboten, wenn
Bücher zugeordnet.

### StatusChanges (`cuid`)

| Element | Typ | Regeln |
|---|---|---|
| `book` | `Association to Books` | Parent |
| `fromStatus` | `Association to BookStatuses` | |
| `toStatus` | `Association to BookStatuses` | |
| `changedAt` | `Timestamp` | Pflicht |
| `changedBy` | `String(255)` | Benutzer-ID oder `System` |
| `comment` | `String(1000)` | Pflicht bei `reject` |

Sortierung in der UI: `changedAt asc`.

### Orders (`cuid`, `managed`)

| Element | Typ | Regeln |
|---|---|---|
| `book` | `Association to Books` | Pflicht |
| `quantity` | `Integer` | `>= 1` („Menge muss mindestens 1 sein“) |
| `price` | `Decimal(9,2)` | Preis zum Bestellzeitpunkt (Kopie) |
| `currency` | `Currency` | Währung zum Bestellzeitpunkt (Kopie) |
| `customer` | `String(255)` | = `$user` (Kunde) |
| `orderedAt` | `Timestamp` | = `$now` |

Unveränderlich nach Anlage (nur `CREATE` über Aktion `order`, `READ` für Vertrieb).

## Zustandsübergänge (FR-010)

```text
           submit (Redakteur)          approve (Lektor, Vier-Augen)      System (Erscheinungsdatum ≤ heute, Europe/Berlin)
  [D] Entwurf ─────────────▶ [R] In Prüfung ─────────────▶ [A] Freigegeben ─────────────▶ [P] Veröffentlicht ── archive (Admin) ──▶ [X] Archiviert
       ▲                          │
       └──────── reject(reason) ──┘
```

| Übergang | Auslöser | Vorbedingungen | Nebenwirkungen |
|---|---|---|---|
| D → R `submit` | Redakteur (Genre-Scope) | Pflichtfelder vollständig/gültig | `submittedBy = $user`, `rejectionReason = null`, Historie |
| R → A `approve` | Lektor | `submittedBy ≠ $user` und `lastEditedBy ≠ $user` | Historie; ggf. sofort A → P |
| R → D `reject` | Lektor | `reason` nicht leer | `rejectionReason = reason`, Historie mit Kommentar |
| A → P (System) | Job / nach `approve` | `releaseDate ≤ heute (Europe/Berlin)` | Historie mit `System` |
| P → X `archive` | Administrator | – | Historie |

Bearbeitbarkeit je Status (FR-015): D = bibliografisch + kaufmännisch (Redakteur); R, A = gesperrt;
P = nur `price`/`currency`/`stock` (Vertrieb); X = unveränderlich. Löschen: nie (`@LIFE-009`).

## Beispieldaten (FR-041)

Referenzdaten (immer geladen) in `db/data/*.csv`: `BookStatuses`, `BookFormats`, `sap.common`
Languages/Currencies/Countries, `Genres`, `GenreAncestors`, `EditorGenres`. Demo-Daten (nur Profil
`development`) in `test/data/*.csv`: `Books`, `BookAuthors`, `Authors`, `Publishers`,
`StatusChanges`, `Orders`.


- ≥ 30 Bücher in allen 5 Status, ≥ 15 Autoren, Genre-Hierarchie ≥ 3 Ebenen
  (z. B. Belletristik > Krimi > Skandinavien; Sachbuch > Geschichte > Mittelalter).
- Pflicht-Sonderfälle (`@DEMO-003`): Buch mit mehreren Autoren; freigegebenes Buch mit
  Erscheinungsdatum in der Zukunft; zurückgewiesenes Buch mit Begründung; veröffentlichtes Buch mit
  Bestand ≤ 5; von `david` eingereichtes Buch in Prüfung.
- Szenario-Namen aus den Features (z. B. „Nachtfrost“, „Sturmzeit“, „Fjordlicht“, „Die Hanse“,
  Autorin „Lena Berg“) werden in den Beispieldaten verwendet; Tests setzen ihren Ausgangszustand in
  den `Given`-Schritten trotzdem selbst (Isolation).
- `EditorGenres`: alice → Belletristik, bob → Sachbuch, david → Belletristik.
- Statushistorie passend zum Status jedes Beispielbuchs.
