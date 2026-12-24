# FinTrack

A personal finance tracking app built with Flutter. FinTrack helps you
record income and expenses, organise them by category, and see where your
money goes through reports and charts. All data is stored locally on your
device with Hive — no account or server needed.

## Features

- Add and delete income/expense transactions (title, category, amount, date)
- Transaction history and category management
- Dashboard with total income, total expenses, and net balance
- Reports: income and expenses grouped by category, and monthly net
  trend over the last 6 months, visualised with charts
- Local storage with Hive — your data stays on your device

## Tech Stack

- Flutter / Dart
- Hive + hive_flutter for on-device persistence
- fl_chart for spending visualisation
- intl for date/currency formatting, google_fonts for typography

## Project Structure

lib/
  models/    # Transaction and category data models (Hive types)
  screens/   # Dashboard, transactions, add transaction, categories,
             # reports, profile
  services/  # Transaction, category, and report logic
  utils/     # Helpers and formatting
  widgets/   # Reusable UI components
  main.dart  # App entry point

## Getting Started

Prerequisites: Flutter SDK installed.

flutter pub get
flutter run

## Author

Abhishek Deshmukh — https://github.com/Abhishek-Deshmukh9
