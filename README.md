# Pulse

A small expense tracker built for the PebbleScore Flutter take-home. It lists
expenses from a remote API, shows a running total in Naira, and lets you add and
delete expenses.

## Features

- Expense list fetched on launch, with loading, empty, and error states.
- Error state has a retry action; the whole list supports pull-to-refresh.
- Add screen with form validation. New expenses are posted to the API and shown
  immediately without refetching the whole list.
- Tap a row for a detail screen, where an expense can be deleted behind a
  confirmation dialog.
- Running total of all expenses, formatted as Nigerian Naira (for example
  `NGN 12,500.00`).

## Running it

Requires Flutter 3.41 / Dart 3.11 or newer.

```
flutter pub get
flutter run
```

The app talks to the hosted mock API and uses `wilson` as its bucket id, set in
`lib/core/constants/api_constants.dart`. The bucket is created on first use and
seeded with a few sample expenses, so there is nothing to configure. Change the
`bucket` constant if you want an isolated data set.

## Tests

```
flutter test
```

The suite covers the pieces where a bug would actually hurt:

- currency formatting from kobo, including sub-Naira amounts;
- model serialisation, including the nullable category and rejection of unknown
  categories;
- the repository and remote data source mapping HTTP failures to typed errors;
- the list and add blocs, covering success, failure, and the local list
  mutations (add prepends and re-sorts, delete removes).

I leaned on unit and bloc tests rather than widget tests because the trickiest
logic lives in the data mapping and state transitions, not in the layout.

## Architecture

Clean architecture, one feature (`expenses`), split into three layers:

```
lib/
  core/            cross-cutting: constants, errors, formatters, dio, theme
  features/expenses/
    domain/        entities, repository interface, use cases (no Flutter here)
    data/          model, remote data source, repository implementation
    presentation/  blocs, pages, widgets
  injection_container.dart   get_it registrations
```

Dependencies point inwards: presentation and data depend on domain, never the
other way around. The data layer throws data-level exceptions
(`ServerException`, `NetworkException`, ...), and the repository translates those
into domain `Failure`s so the presentation layer only ever deals with one error
vocabulary.

### State management

I used **Bloc** (`flutter_bloc`).

- The list screen is a full `Bloc`. It has several event sources (initial load,
  pull-to-refresh, an expense added elsewhere, an expense deleted elsewhere) and
  is the single source of truth for the list and the total, so the explicit
  event/state model earns its keep here.
- The add and delete flows are `Cubit`s. They are simple request/response
  interactions (submit, then success or failure), so events would be ceremony.

The add and detail screens do not reach into the list bloc directly. They pop
with a result, and the list screen turns that result into an `ExpenseAdded` or
`ExpenseRemoved` event. This keeps the blocs decoupled and easy to test.

I deliberately did not use `Either`/`dartz`. For an app this size, throwing typed
failures and catching them in the blocs is just as testable with less machinery.

### A note on the API's timing

The brief warns that a newly created expense may take a moment to appear in the
GET list. The 201 response already contains the full expense, so on a successful
add I insert that object into the in-memory list rather than refetching. The UI
updates instantly and never depends on read-after-write consistency.

## Trade-offs I am least happy about

- **Pull-to-refresh can briefly hide a just-added expense.** Because add and
  delete mutate the local list optimistically while refresh replaces it with the
  server's view, a manual refresh right after adding can drop the new row until
  the backend catches up. With more time I would reconcile the two (merge local
  pending items, or refresh with a short backoff).
- **Cross-screen coordination lives in the widget layer.** Passing results back
  through `Navigator.pop` keeps blocs decoupled, but the wiring sits in
  `ExpenseListView`. With more screens I would consider a single expenses bloc
  provided above the navigator instead.
- **Money input is a decimal field converted to kobo with `round()`.** It works
  for the happy path and the server has the final say on validation, but I would
  add a dedicated currency input formatter and stricter client-side bounds for a
  real release.

## What I would do next

- Widget tests for the add form and a small integration test across the list
  states.
- Offline caching of the last known list so launch is not blocked on the network.
- Category filtering and a simple per-category breakdown.
- Edit support (the mock API does not expose an update endpoint yet).
