# Storehouse

Storehouse is a local-first Flutter warehouse inventory app for tracking items,
their stock movements, and where they are stored.

## Features

- Add, edit, view, and archive items (with undo) with SKU, barcode, unit and
  conversion details, cost/selling prices, reorder level, and optional photo.
- Derive stock from opening-balance and in/out movement records; stock is never
  edited directly.
- Organize inventory locations as Warehouse → Zone → Aisle → Shelf → Bin.
- Create, rename, archive, and restore locations; search or drill down to a bin
  when assigning stock.
- Track stock per bin, including adding stock to multiple bins for one item.
- Receive, issue, transfer, and adjust stock through movement records, with
  source-bin validation that prevents issuing or transferring unavailable stock.
- Review item movement history or the global movement register, filterable by
  type, item, location, and date range.
- Keep reference numbers, supplier/customer, batch, expiry, notes, and the
  signed-in username with each movement.
- Manage supplier and customer contacts with phone, email, address, and notes;
  archive contacts without changing historical movement details.
- Track remaining stock by batch and expiry date. Issue, transfer, or adjust
  stock from a selected batch, with FEFO suggestions followed by FIFO.
- Review expired stock and batches expiring within the default 30-day window.
- Calculate per-bin and total stock from movement records, caching totals during
  the session and rebuilding them from movements when required.
- Scan item barcodes or QR codes to find items, prefill a new item's barcode,
  or start an IN/OUT movement; Windows and web use manual barcode entry.
- Generate QR and Code 128 item labels as PDFs for sharing or printing.
- Track category, notes, and low-stock status.
- Search, filter by category, and sort the inventory.
- Review totals and category/location summaries.
- Maintain supplier and customer directories and inspect expiry alerts.
- Review a warehouse dashboard with total stock value, reorder and expiry
  counts, today's IN/OUT totals, and recent movements.
- Use the 14-day movement chart, stock value by category, and a low-stock list
  with a quick receive action.
- Review current stock by item or location, stock value by category, movements
  for a selected date range, low stock, expiring lots, and slow/dead stock
  without an OUT movement during a configurable period.
- Export and share any report as an Excel workbook or a paginated PDF.
- Start and resume stock count sessions for a warehouse or any location in its
  hierarchy. Enter counts manually or scan an item's barcode, then choose its
  bin; add item/bin pairs for unexpected stock.
- Review system-versus-counted differences and confirm them as count-correction
  adjustment movements; if any stock movement is recorded during a count, start
  a fresh count before confirming to avoid reconciling against stale stock.
- Keep completed and in-progress stock count sessions in local storage.
- Receive local low-stock and expiry notifications on supported native
  platforms after granting notification permission.
- Persist inventory and the demo login session locally with Hive CE.
- Light and dark themes, responsive layouts, and accessible text scaling.
- Switch between English and Arabic (or follow the device language) with full
  right-to-left layout support; strings are managed in ARB files under
  `lib/l10n/`.
- Configure theme, language, default low-stock threshold, expiry warning window,
  and default unit in Settings; preferences persist locally.
- Use a bottom navigation bar on phones and a navigation rail on tablets and
  Windows desktop.

### Demo sign-in

Enter any non-empty username and the password `123`. This is demo-only
authentication, not a security boundary or production login. The app remembers
the signed-in username and role locally; it does not persist the password.

### Local roles and activity history

- Admin can manage users and roles as well as all inventory features.
- Manager can manage inventory, locations, and contacts, but not user roles.
- Storekeeper can record movements, scan items, and complete stock counts.
- Viewer has read-only access.
- Admins can assign roles from **Manage users** in the account menu. A new
  username receives the Admin role by default in this demo implementation.
- **Activity log** records item, movement, location, contact, and stock-count
  actions with the actor and timestamp. Movement records also retain their
  `createdBy` field.

Roles and audit records are stored locally in Hive. They are intended for a
single-device demo and are not secure authentication or a tamper-proof audit
trail; multi-user enforcement and trusted identity require a backend.

### Settings and languages

The Settings page is available from the account menu. It stores preferences in
a Hive box along with the inventory data:

- **Theme**: system, light, or dark.
- **Language**: device language, English, or Arabic. Arabic switches the app to
  right-to-left layout.
- **Inventory defaults**: default low-stock threshold (suggested when creating
  items), expiry warning window (used by expiry alerts and the expiry page), and
  default unit of measure.

The report screen's table, titles, PDF/Excel export actions, and most UI text
follow the selected language. PDF files use the built-in PDF font and therefore
keep report column labels and titles in English to avoid missing Arabic glyphs;
Excel workbooks support Arabic text. Exported report values such as stored unit
names and historical movement reasons remain in the language in which they were
recorded.

## Screenshots

| Screen | Placeholder |
| --- | --- |
| Overview | Replace with a screenshot of dashboard metrics, alerts, and charts. |
| Storage | Replace with a screenshot of the searchable item list or wide-screen grid. |
| Locations | Replace with a screenshot of the location hierarchy and bin picker. |
| Movements | Replace with a screenshot of the movement register and filters. |
| Stock counts | Replace with a screenshot of count progress and differences. |
| Reports | Replace with a screenshot of report selection and export actions. |
| Item details | Replace with a screenshot of stock value, stock by location, and history. |
| Item label | Replace with a screenshot of the generated QR/barcode label PDF. |
| Settings | Replace with a screenshot of language, theme, and inventory defaults. |

## Project structure

```text
lib/
  main.dart
  app.dart
  core/
    constants/
    data/
    theme/
  features/
    auth/
      data/
      models/
      state/
      auth_service.dart
      login_page.dart
      user_management_page.dart
    settings/
      data/
      models/
      state/
      ui/
        settings_page.dart
    storage/
      data/
        activity_log_repository.dart
      models/
      services/
        local_alert_service.dart
        report_export_service.dart
        warehouse_report_service.dart
      state/
      ui/
        pages/
          expiry_tracking_page.dart
          party_management_page.dart
          storage_reports_page.dart
          storage_counts_page.dart
          stock_count_session_page.dart
        widgets/
  l10n/
    app_en.arb
    app_ar.arb
    l10n.dart
    generated/
  shared/
    widgets/
assets/
  branding/
l10n.yaml
test/
  features/
    auth/data/
    settings/
      data/
      models/
    storage/
      data/
      models/
      services/
      state/
  widget_test.dart
```

The UI reads and updates inventory through the repository-backed Riverpod
controller. Hive CE stores item JSON, stock movement records, and count session
JSON in separate boxes, with the warehouse hierarchy in its own box, in the app
support directory. Existing saved quantities and free-text locations are
migrated to opening-balance movements assigned to generated legacy bins; older
movement location fields are migrated to source and destination bins.

## Cloud sync and offline support (prepared, not enabled)

The app already keeps cloud-facing dependencies out of its UI and controllers:
inventory, contacts, sessions, roles, and activity records are all accessed
through repository interfaces. Hive implementations currently provide the local
adapters. A `SyncRepository` contract in `lib/core/data/sync_repository.dart`
also defines the future push/pull/status boundary. The default implementation
is deliberately disabled and reports offline, so no network sync, account
linking, or cloud database is required today.

When cloud sync is requested, implement it in this order:

1. Replace each Hive implementation with a remote or hybrid repository that
   still implements the existing `StorageRepository`, `PartyRepository`,
   `SessionRepository`, `UserRoleRepository`, and `ActivityLogRepository`
   interfaces.
2. Add a sync metadata field to every persisted entity: stable server ID,
   `updatedAt`, `deletedAt` or tombstone state, and a device-specific revision.
   Preserve Hive as the offline source of truth and queue all writes locally
   before attempting network transfer.
3. Implement `SyncRepository.push` and `SyncRepository.pull` for the chosen
   backend. Firebase Firestore or Supabase can be adapters behind this contract;
   neither is currently connected.
4. Use movement IDs and item/location/party IDs as stable keys. Movement
   records must remain append-only and must never be updated or deleted during
   normal synchronization. Resolve item metadata conflicts using `updatedAt`,
   revision, and an explicit conflict policy.
5. Rebuild stock totals and batch balances locally from the merged movement
   history after any pull. Do not sync or overwrite computed stock quantities,
   because stock must remain derived from movements.
6. Merge remote and local sessions carefully. Authentication belongs in the
   backend service, while Hive only caches the authorized local session.
   Roles and sensitive audit data must be checked by backend rules.
7. Upload the queued changes when connectivity returns, download changes since
   the last cursor, apply remote tombstones, and retry transient failures with
   backoff. Surface conflicts rather than silently overwriting warehouse data.
8. Add backend integration tests plus offline/online transition tests for
   repeated writes, duplicate deliveries, concurrent edits, movement ordering,
   and cached stock rebuilds.

## Run locally

Install Flutter, then run:

```shell
flutter pub get
flutter run
```

On Windows, enable Developer Mode (or otherwise enable symlink support) before
building, as required by Flutter plugins such as `path_provider`.
On mobile, allow camera access to scan barcodes. Windows and web use the manual
barcode-entry flow instead.
Local alerts are checked when the app loads inventory and after inventory
changes; they do not run a background schedule while the app is closed.

## Tests and analysis

```shell
flutter analyze
flutter test
```

After editing ARB files in `lib/l10n/`, regenerate localization code with:

```shell
flutter gen-l10n
```

## Branding assets

The launcher icon and native splash use the Storehouse brand green. Their source
images are in `assets/branding/`; regenerate platform assets after changing
those images or their configuration:

```shell
dart run flutter_launcher_icons
dart run flutter_native_splash:create
```
