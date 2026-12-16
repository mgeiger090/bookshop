# Contract: OData-V4-Services

Alle Services: OData V4, Pfad `/odata/v4/<service>`, Fehlertexte Deutsch aus
`app/_i18n/messages_de.properties`. Entitätsdetails: [data-model.md](../data-model.md).
Berechtigungen: [authorization.md](./authorization.md).

## CatalogService — `/odata/v4/catalog` — `@requires: 'Customer'`

| Entität | Basis | Operationen | Hinweise |
|---|---|---|---|
| `Books` | `Books where status.code = 'P'` | READ | `@cds.search` (title, subtitle, authors.author.name, keywords); Felder ohne `submittedBy`, `lastEditedBy`, `rejectionReason`, `history`; `genreScope` (1:n auf `GenreAncestors`) für Filter inkl. Untergenres |
| `Genres`, `Authors`, `Publishers`, `Languages`, `BookFormats` | Stammdaten | READ | Value Helps |

| Aktion | Bindung | Flow | Parameter | Fehler |
|---|---|---|---|---|
| `order` | `Books` | `@from: #Published` | `quantity: Integer` | „Menge muss mindestens 1 sein“; „Nicht genügend Bestand“; 404 „Buch nicht gefunden“ |

Rückgabe `order`: angelegte `Orders`-Instanz (ID, quantity, price, currency, orderedAt).

## EditorialService — `/odata/v4/editorial` — `@requires: 'Editor'`

| Entität | Basis | Operationen | Hinweise |
|---|---|---|---|
| `Books` | `Books` (Genre-Scope des Benutzers) | READ, CREATE, UPDATE (Draft) | `@odata.draft.enabled`; `isMine = (createdBy = $user or lastEditedBy = $user)`; DELETE → „Bücher können nicht gelöscht werden“ |
| `Books.authors` | Komposition | im Draft | Sortierung `position` |
| `Books.history` | Komposition | READ | |
| `Authors` | `Authors` | READ, CREATE, UPDATE, DELETE (Draft) | DELETE bei Zuordnung → „Autor ist Büchern zugeordnet“ |
| `Genres` | Genres im Scope des Benutzers | READ | Value Help für `genre` |
| `Publishers`, `Languages`, `BookFormats`, `Currencies` | | READ | Value Helps |

| Aktion | Bindung | Flow | Parameter | Fehler |
|---|---|---|---|---|
| `submit` | `Books` | `@from: #Draft @to: #InReview` | – | „Pflichtfeld fehlt: <Feld>“; „ISBN-13 muss 13 Ziffern haben“; „Prüfziffer ungültig“; „Aktion im aktuellen Status nicht erlaubt“ |

Weitere Regeln: Anlegen/Ändern außerhalb Genre-Scope → „Keine Berechtigung für dieses Genre“;
`EDIT` eines Nicht-Entwurfs → „Nur Entwürfe können bearbeitet werden“; Draft-Lock →
„Buch wird gerade von <user> bearbeitet“; ISBN-Dublette → „ISBN bereits vergeben“; veröffentlichte
Bücher: bibliografische Änderungen → „Bibliografische Daten veröffentlichter Bücher sind gesperrt“.

## ReviewService — `/odata/v4/review` — `@requires: 'Reviewer'`

| Entität | Basis | Operationen | Hinweise |
|---|---|---|---|
| `Books` | `Books where status.code = 'R'` | READ | genreübergreifend; `canApprove = (submittedBy <> $user and lastEditedBy <> $user)`; Änderung → „Keine Berechtigung“ |
| `Books.authors`, `Books.history` | | READ | |

| Aktion | Bindung | Flow | Parameter | Fehler |
|---|---|---|---|---|
| `approve` | `Books` | `@from: #InReview @to: #Approved`; `@Core.OperationAvailable: (:in.canApprove)` | – | „Vier-Augen-Prinzip: eigene Bücher können nicht freigegeben werden“; „Aktion im aktuellen Status nicht erlaubt“ |
| `reject` | `Books` | `@from: #InReview @to: #Draft` | `reason: String` (Pflicht) | „Begründung erforderlich“ |

Nach `approve`: bei `releaseDate ≤ heute (Europe/Berlin)` sofort `P` (zweiter Historieneintrag „System“).

## SalesService — `/odata/v4/sales` — `@requires: 'Sales'`

| Entität | Basis | Operationen | Hinweise |
|---|---|---|---|
| `Books` | `Books where status.code in ('P','X')` | READ, UPDATE (Draft) | editierbar nur `price`, `currency`, `stock`; andere Felder → „Bibliografische Daten veröffentlichter Bücher sind gesperrt“; Status X → „Archivierte Bücher können nicht geändert werden“; ungültige Werte → Hinweise gemäß `@SALES-004` |
| `Books.orders` | Assoziation | READ | Abschnitt „Bestellungen“ |
| `Orders` | `Orders` | READ | alle Bestellungen: Buch, Menge, Preis, Kunde, Zeitpunkt |

## AdminService — `/odata/v4/admin` — `@requires: 'Admin'`

| Entität | Basis | Operationen | Hinweise |
|---|---|---|---|
| `Books` | `Books` (alle Status) | READ | Bearbeitung → „Bibliografische Daten …“ bzw. Status-Hinweise |
| `Genres` | `Genres` | READ, CREATE, UPDATE, DELETE (Draft) | `parent` immutable; Komposition `editors` (Redakteur-Zuordnungen); DELETE bei Verwendung → „Genre wird noch verwendet“ |
| `Publishers` | | CRUD | DELETE bei Verwendung abgelehnt |
| `Languages` | `sap.common.Languages` | CRUD | DELETE bei Verwendung abgelehnt |

| Aktion | Bindung | Flow | Fehler |
|---|---|---|---|
| `archive` | `Books` | `@from: #Published @to: #Archived` | „Aktion im aktuellen Status nicht erlaubt“ |

## Internes Verhalten (keine Schnittstelle)

- `lifecycle.publishDueBooks(now)`: läuft alle 5 Minuten (`cds.spawn`, privilegierter Benutzer) und
  nach jedem `approve`; Zeitbasis Europe/Berlin.
- Jeder Statuswechsel schreibt genau einen `StatusHistory`-Eintrag; abgelehnte Aufrufe schreiben
  keinen (`@AUTH-001`).
