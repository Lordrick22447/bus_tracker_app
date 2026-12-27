# Bus Tracker App

A Flutter app that shows live bus locations, using Cloud Firestore.

- **Students** choose a bus and see its location, route and estimated arrival. No login is needed.
- **Drivers** log in, choose a bus and share their location while the driver screen is open.
- **Admins** view, add and delete buses and drivers.

## Run

The Firebase config files hold API keys, so they are not in this repository. Create your own first with the [FlutterFire CLI](https://firebase.google.com/docs/flutter/setup):

```
flutterfire configure
```

Then run the app:

```
flutter pub get
flutter run
```

## Known limitations

- Login does not use Firebase Authentication yet, and admin passwords are stored as plain text. Fix this before real use.
- Location sharing is not set up to continue in the background.
