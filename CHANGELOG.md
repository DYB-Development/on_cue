# Changelog

All notable changes to this project will be documented in this file.

## [0.4.0] - 2026-12-02

### Added
- An error a handler raises is reported through Rails.error, the item stays unfired and is tried again on the next run, and the other due items still fire.
- Each item is locked and checked again before it fires, so two runs of the due job at once fire it only once.
- Scheduling an item for a handler that is not registered raises OnCue::UnknownHandler, naming the handler.

## [0.3.0] - 2026-12-02

### Added
- A mounted page lists the current account's upcoming items in due order and its fired items, most recent first, behind the host app's sign-in check, drawn with Keystone UI.

## [0.2.0] - 2026-12-02

### Added
- `OnCue.reschedule` moves a record's unfired item for a handler to a new time, or schedules one when there is none, and leaves fired items as they are.

## [0.1.0] - 2026-12-02

### Added
- `OnCue.schedule` stores an item for a record and an account at a time or a date, and `OnCue::DueJob` hands each due item to the handler the host registered and records when it fired and what the handler returned.
