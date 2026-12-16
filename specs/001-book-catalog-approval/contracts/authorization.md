# Contract: Rollen, Berechtigungen, Mock-User und XSUAA

## CAP-Rollen

| CAP-Rolle | Fachrolle | Service(s) | Fiori-Apps |
|---|---|---|---|
| `Customer` | Kunde | CatalogService | shop |
| `Editor` | Redakteur | EditorialService | editorial, authors |
| `Reviewer` | Lektor | ReviewService | review |
| `Sales` | Vertrieb | SalesService | sales, orders |
| `Admin` | Administrator | AdminService | admin, genres, publishers, languages |

Alle Services: zusätzlich `authenticated-user` implizit; anonymer Zugriff → 401 (`@AUTH-002`).
Mehrfachrollen erhalten die Vereinigung (`@AUTH-003`).

## Sichtbarkeit nach Rolle und Status (FR-028a)

| Rolle | D | R | A | P | X | Einschränkung |
|---|---|---|---|---|---|---|
| Kunde | – | – | – | ✔ | – | |
| Redakteur | ✔ | ✔ | ✔ | ✔ | ✔ | nur Genres aus `EditorGenres` inkl. Untergenres |
| Lektor | – | ✔ | – | – | – | genreübergreifend |
| Vertrieb | – | – | – | ✔ | ✔ | |
| Administrator | ✔ | ✔ | ✔ | ✔ | ✔ | |

Nicht sichtbar ⇒ 404 „Buch nicht gefunden“.

## Aktionen nach Rolle und Status (FR-034)

| Aktion | Rolle | Status | Zusatzbedingung |
|---|---|---|---|
| Bearbeiten (Draft) | Redakteur | D | Genre-Scope; nicht von anderem Benutzer gesperrt |
| Preis/Bestand ändern | Vertrieb | P | – |
| Einreichen | Redakteur | D | Genre-Scope, Pflichtfelder |
| Freigeben | Lektor | R | Vier-Augen-Prinzip |
| Zurückweisen | Lektor | R | Begründung |
| Archivieren | Administrator | P | – |
| Bestellen | Kunde | P | Menge ≥ 1, Bestand ausreichend |
| Löschen Buch | – | – | nie |

## Mock-User (Profil `[development]`, `cds.requires.auth.kind = mocked`)

| Benutzer | Passwort | CAP-Rollen | Genre-Zuordnung (`EditorGenres`, CSV) |
|---|---|---|---|
| alice | (leer) | Editor | Belletristik |
| bob | (leer) | Editor | Sachbuch |
| clara | (leer) | Reviewer | – |
| david | (leer) | Editor, Reviewer | Belletristik |
| erik | (leer) | Sales | – |
| frida | (leer) | Admin | – |
| karl | (leer) | Customer | – |

Die Standard-Mock-User von CAP (alice/bob mit Rolle `admin` usw.) werden durch diese Liste
ersetzt (`users` mit `"*": false`).

## XSUAA (`xs-security.json`, Profil `[production]`)

- `xsappname`: `bookshop`, `tenant-mode`: `dedicated`.
- **Scopes** (Name = CAP-Rolle): `$XSAPPNAME.Customer`, `$XSAPPNAME.Editor`,
  `$XSAPPNAME.Reviewer`, `$XSAPPNAME.Sales`, `$XSAPPNAME.Admin`.
- **Role-Templates**: je Scope ein Template gleichen Namens (`Customer`, `Editor`, `Reviewer`,
  `Sales`, `Admin`).
- **Role-Collections**:

| Role-Collection | Role-Template-Referenzen | Beschreibung |
|---|---|---|
| `Bookshop_Customer` | `$XSAPPNAME.Customer` | Kunden des Shops |
| `Bookshop_Editor` | `$XSAPPNAME.Editor` | Redaktion |
| `Bookshop_Reviewer` | `$XSAPPNAME.Reviewer` | Lektorat |
| `Bookshop_Sales` | `$XSAPPNAME.Sales` | Vertrieb |
| `Bookshop_Admin` | `$XSAPPNAME.Admin` | Administration |

Benutzer mit mehreren Fachrollen (z. B. david) erhalten mehrere Role-Collections. Die
Genre-Zuordnung bleibt in der Anwendung (AdminService → Genres → Redakteure), nicht in XSUAA.
