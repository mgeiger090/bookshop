# Quickstart: Buchkatalog lokal starten und validieren

Details zu Modell und Schnittstellen: [data-model.md](./data-model.md),
[contracts/services.md](./contracts/services.md), [contracts/authorization.md](./contracts/authorization.md).

## Voraussetzungen

- Node.js 24, `@sap/cds-dk` 10 global (`npm i -g @sap/cds-dk`)
- Für Deployment (optional): `mbt`, `cf`-CLI mit MultiApps-Plugin, BTP-Subaccount mit HANA Cloud

## Setup und Start

```sh
npm install
cds watch            # Profil development: SQLite in-memory + CSV-Beispieldaten, auth mocked
```

- Launchpad-Sandbox: <http://localhost:4004/launchpage.html> (Kacheln je App)
- Service-Index: <http://localhost:4004/>
- Anmeldung per Basic-Auth mit einem Mock-User (Passwort leer). Für Rollenwechsel ein privates
  Browserfenster verwenden.

## Validierungsszenarien (manuell, je Rolle)

| # | Benutzer | Schritt | Erwartung | Szenario |
|---|---|---|---|---|
| 1 | karl | Shop öffnen, nach Autor/Genre filtern; ein bestimmtes Buch suchen | nur veröffentlichte Bücher; Genre-Filter enthält Untergenres; Buch nach ≤ 3 Interaktionen gefunden (SC-005) | `@SHOP-001`–`@SHOP-005` |
| 2 | alice | Redaktion öffnen | Startliste „Meine Entwürfe und zurückgewiesenen Bücher“, zurückgewiesene markiert | `@LIST-001`, `@LIST-002` |
| 3 | alice | neues Buch in „Belletristik > Krimi“ anlegen, speichern, einreichen | Status „In Prüfung“, Historie-Eintrag | `@EDIT-001`, `@EDIT-007` |
| 4 | alice + david | beide öffnen denselben Entwurf zum Bearbeiten | david erhält „Buch wird gerade von alice bearbeitet“ | `@EDIT-013` |
| 5 | clara | Lektorat öffnen, Buch zurückweisen (mit Begründung), dann freigeben | Status Entwurf bzw. Freigegeben/Veröffentlicht | `@REVIEW-003`, `@REVIEW-002`, `@LIFE-003` |
| 6 | david | eigenes eingereichtes Buch im Lektorat öffnen | „Freigeben“ nicht angeboten | `@LIST-007` |
| 7 | erik | Vertrieb öffnen, Preis/Bestand ändern, Bestellungen ansehen | Startliste mit Bestand > 0, „niedriger Bestand“ ≤ 5 | `@SALES-001`, `@LIST-004` |
| 8 | frida | Admin: Buch archivieren, Untergenre anlegen, Redakteur zuordnen | Status „Archiviert“; Zuordnung sofort wirksam | `@LIFE-006`, `@ADMIN-001`, `@ADMIN-004` |
| 9 | alle | Kompletter Durchlauf Anlegen → … → Bestellen | < 5 Minuten | `@DEMO-004`, SC-002 |

## Automatisierte Validierung (Quality Gates)

```sh
npm test                 # jest + jest-cucumber + cds.test (In-Memory) inkl. Unit-Tests
npm run test:coverage    # schreibt test/reports/behaviour.json; Exit ≠ 0 bei < 100 % oder @wip
npm run lint             # cds lint + ESLint
npx cds compile srv --to xsuaa   # Abgleich Scopes ↔ xs-security.json
```

Erwartung: alle 71 Szenarien grün, Behaviour-Coverage 100 %, keine Lint-Fehler. Zusätzlich vor Merge
UI5-Linter und Manifest-Validierung je App (ui5-MCP `run_ui5_linter`, `run_manifest_validation`).

## Deployment-Vorbereitung (BTP, optional)

```sh
mbt build                       # erzeugt mta_archives/bookshop_*.mtar (Profil production: HANA, XSUAA)
cf deploy mta_archives/bookshop_*.mtar
```

Danach im BTP-Cockpit Role-Collections `Bookshop_*` den Benutzern zuweisen und als Administrator
Redakteuren Genres zuordnen.
