# TMA3084_G02_106647_Hotel_Reservation_App

[![CI](https://github.com/vctrngui/TMA3084_G02_106647_Hotel_Reservation_App/actions/workflows/ci.yml/badge.svg)](https://github.com/vctrngui/TMA3084_G02_106647_Hotel_Reservation_App/actions/workflows/ci.yml)

A Flutter hotel reservation app for TMA3084 Software Engineering Laboratory (Lab 06, Lesson 08, Group G02).

## Features

- Booking form with validation for guest name, phone number, check-in date and hotel policy
- Guest count slider, room preference selector, breakfast switch and date picker
- Room list with expandable room details
- Minimalist blush pink and sage green theme with animations

## Run the app

In VS Code, launch the `hotel_reservation_app` configuration. Or run:

```
flutter pub get
flutter run -d chrome
```

The map uses OpenStreetMap tiles and needs an internet connection, but no
MapTiler key. The map displays OpenStreetMap attribution.

For local web development, Firebase App Check uses its web debug provider.
On the first run, copy the debug token printed in the browser developer console
and register it under **Firebase Console → App Check → Apps → Manage debug
tokens**. Reload the app after registering it. For a production web build,
provide the reCAPTCHA site key configured for the web app with
`--dart-define=APP_CHECK_RECAPTCHA_SITE_KEY=<site-key>`.

## Test

```
flutter analyze
flutter test --coverage
```

GitHub Actions runs analyze and the tests on every push to `main`, checks that line coverage is at least 60%, and uploads the result as the `coverage-report` artifact.

## Version

Current release: `v0.2.0-prototype`