# Expense Splitter App

A Flutter application that helps groups split bills either equally or with custom amounts per person.

## Features

- **Equal Split** — divides the total bill evenly across all participants; shows each person's share in both dollar amount and percentage
- **Custom Split** — lets you enter individual amounts for each person with a real-time balance indicator showing how much is remaining or over-allocated
- **Dynamic people count** — add or remove participants (1–20 people) using +/− buttons
- **Balance validation** — green "Fully Allocated" when amounts match; red warning showing remaining amount or how much the total was exceeded

## Screens

| Equal Split | Custom Split |
|---|---|
| Total divided evenly with % shown | Per-person editable fields with live balance |

## How to Use

1. Enter the **total bill amount** in the top field
2. Adjust the **number of people** using the +/− buttons
3. Choose a split mode:
   - **Split Equally** — amounts are calculated automatically
   - **Custom Amount** — enter each person's share manually; the balance indicator turns green when fully allocated
4. Review each person's amount and percentage

## Tech Stack

- Flutter (Material 3)
- Dart
- `SegmentedButton` for split mode toggle
- `TextEditingController` list for dynamic custom-amount inputs

## Getting Started

```bash
flutter pub get
flutter run
```

Requires Flutter SDK ≥ 3.9.2.
