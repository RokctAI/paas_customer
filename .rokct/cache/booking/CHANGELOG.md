## 1.4.0

- feat: every sheet and question (customer reservation cancel) opens through base_sdk's shared app sheet (showAppSheet / askAppConfirm, app_sheet.dart) in the app's own light and dark colours; the old showCustomModalBottomSheet / showCustomModalBottomDragSheet calls, AlertDialogs and ModalWrap / ModalDrag shells are gone (Ray, 29 Nov: no old-style modals). Needs base_sdk 1.118.2.

## 1.3.0

- feat: manager booking field prompts and confirms use the shared app sheet (no AlertDialog). Needs base_sdk 1.118.2.

## 1.2.7

- Tablets: manager and customer pages keep a readable width or are marked single plane.

## 1.2.6

- feat(i18n): bundled Afrikaans (and missing English) copy for every translation key this SDK uses, so both languages are complete.

## 1.2.5

- feat(render): templates/render/booking.render.yaml binds the manager tour steps shop_reservations, reservation_tables and reservation_schedule.

## 1.2.4

- chore(compliance): compliance-ignore comments with reasons for the sdk_validator --compliance findings; no behaviour change.

## 1.2.3

* fix(manifest): remove the duplicate empty top-level `installs` key that overrode the demo fixture install. Manifest only.

## 1.2.2

* chore(guide): version for the coach-mark guide mounted on this SDK's primary page (base_sdk GuideHost and GuideAnchor). The mount landed without a version change. Needs base_sdk >= 1.92.0.

## 1.2.1

* fix(manifest): install the `assets/demo/booking` fixtures from the top-level
  `installs` instead of one `app_type` block, so every compose that
  registers the `assets/demo/booking/` pubspec entry also has the directory
  behind it (flutter failed with "unable to find directory entry").

## 1.2.0

* feat(demo): demo runs the real repositories through base_sdk's
  `DemoGatewayInterceptor` (requires base_sdk >= 1.73.0). The DI hooks
  register only the real repositories and register the
  `assets/demo/booking` fixture directory; every platform cmd a demo session
  sends is answered from `templates/assets/demo/booking/<cmd>.json`, and an
  unknown cmd fails loudly with `DemoFixtureMissing`.
* Removed: `DemoBookingRepository`, `DemoSellerBookingRepository`, and the
  demo-session swap code that chose them.

## 1.1.1

* fix(theme): surfaces, cards, ink and strokes now follow the app's light/dark
  mode instead of hardcoded light colours or static theme reads.

## 1.1.0

* Recovers the table-reservation flow that was lost in the shell -> SDK
  extraction. Provenance: paas_pos@78ccee4520666ca15788cccf5b9638ee1e6140ab
  (`lib/src/presentation/pages/tables/*`, `tables_notifier.dart`,
  `repository/table_repository*.dart`, the booking models) and
  paas_customer@326092266d7483bf5a35c08bdff32b9909a9e9bd
  (`reservation_shops.dart`, the profile / notification reservation gates,
  `AppHelpers.getReservationEnable`).
  * WHAT WAS LOST: 1.0.x installed one customer template
    (`reservation_shops.dart`, a `{webUrl}/reservations` web hand-off) with
    no route, no repository, no `lib/`, and marketplace_sdk kept its own
    copy behind the profile's Reservation button. The seller side
    (paas_pos's TablesPage: bookings list, status changes, working / closed
    days) was not carried at all, and the flag that shows the button
    (`reservation_enable_for_user`) is not served by core's
    `get_global_settings`, so the button never appeared.
* Customer block (`app_type.customer`): `/reservations` (my reservations,
  cancel) and `/new-reservation` (shop -> section -> table -> day / time /
  duration / guests / note -> confirm; `?shopId=` pre-selects the shop).
  Signed-out users get the login gate. Days honour the shop's working days
  and closed dates; times honour the booking-hours slot, the working day,
  and Reservation Settings' lead time; durations honour the slot's
  `max_time`.
* Seller block (`app_type.manager`; POS shells compose the same manager
  persona - no sibling SDK declares a pos persona, and declaring one would
  make the composer strip `lib/src/manager/` from a pos compose):
  `/shop-reservations` (status tabs; mark
  Accepted / New / Cancelled), `/reservation-tables` (section + table
  CRUD), `/reservation-schedule` (booking hours, weekly working days,
  closed dates). A RESERVATIONS group is registered on base_sdk's
  ProfileSectionRegistry (order 135) from the role di_hook, so the manager
  profile host reaches the screens without merchants_sdk changing.
* Visibility flag: `BookingSettingsBridge` (top-level di_hook, order 30)
  wraps the registered `SettingsRepositoryFacade` so `getGlobalSettings()`
  carries `reservation_enable_for_user` from the booking-owned
  `api.booking.get_booking_settings` (Permission Settings
  `enable_reservations`). `AppHelpers.getReservationEnable()` and
  marketplace's gate work unchanged; core is untouched.
* Server (booking/frappe, same change): `check_shop_permission` no longer
  calls the non-existent `frappe.has_role` (every seller call raised
  before this) and accepts the shop owner (`Shop.user`); reads use
  `get_all` (the booking doctypes grant read to System Manager only, so
  `get_list` returned nothing to customers and sellers); writes are
  authorised by the API's shop scoping and applied with
  `ignore_permissions`; NEW `get_shop_booking_schedule` (the read half of
  `manage_shop_booking_working_days` / `_closed_dates`) and NEW
  `get_booking_settings`.
* Demo (`--dart-define=IS_DEMO=true`): `DemoBookingRepository` and
  `DemoSellerBookingRepository` serve seeded sections, tables, a slot, a
  weekly schedule and an evening of reservations from memory.
* Not recovered (no server counterpart): paas_pos's `getStatistic`
  (booking statistics), `getTableInfo` (`get_booking?id`) and the
  `disableDates` stub.
* Validation: no Dart / Flutter toolchain was available where this was
  written; every import and referenced symbol was checked by hand against
  base_sdk 1.50.x and the sibling SDKs. `flutter analyze` on the composed
  shells is the gate.

## 1.0.2

* Pre-recovery state: one customer template install, no routes.
