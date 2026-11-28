# TMA3084_G02_106647_Hotel_Reservation_App

[![CI](https://github.com/vctrngui/TMA3084_G02_106647_Hotel_Reservation_App/actions/workflows/ci.yml/badge.svg)](https://github.com/vctrngui/TMA3084_G02_106647_Hotel_Reservation_App/actions/workflows/ci.yml)

A Flutter hotel reservation app for TMA3084 Software Engineering Laboratory (Lab 06, Lesson 08, Group G02).

## Features

- Booking form with validation for guest name, phone number, check-in date and hotel policy
- Guest count slider, room preference selector, breakfast switch and date picker
- Room list with expandable room details
- Minimalist blush pink and sage green theme with animations

## Run the app

```
flutter pub get
flutter run
```

## Test

```
flutter analyze
flutter test --coverage
```

GitHub Actions runs analyze and the tests on every push to `main`, checks that line coverage is at least 60%, and uploads the result as the `coverage-report` artifact.

## Version

Current release: `v0.2.0-prototype`