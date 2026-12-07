## 1.3.0

- feat: every sheet and question (subscription payment-method picker and cancel question) opens through base_sdk's shared app sheet (showAppSheet / askAppConfirm, app_sheet.dart) in the app's own light and dark colours; the old showCustomModalBottomSheet / showCustomModalBottomDragSheet calls, AlertDialogs and ModalWrap / ModalDrag shells are gone (Ray, 29 Nov: no old-style modals). Needs base_sdk 1.118.2.

# Changelog

## 1.2.4

- feat(i18n): Afrikaans copy for 11 translation keys this SDK uses and English copy for 9, so both languages are complete. No behaviour change in English except proper wording where a key was humanized.

## 1.2.3

- fix(loading): page-level spinners replaced by the base_sdk shimmer `Loading()` (Ray, 2026-11-13: "Remove spinners where you can and use shimmers in the apps").

