# Study Slate

Study Slate is a Flutter coursework planner. It brings deadlines from different courses into one list so students can see what needs attention today, how much time they have budgeted, and what they have finished this week.

## Demo

The 33-second demo shows the running Flutter web build at phone size. It demonstrates adding coursework, searching, marking work complete, checking weekly progress, and retrieving the saved assignment after a reload.

[Download the demo (MP4)](docs/study-slate-demo.mp4) · [Demo transcript](docs/demo-transcript.md)

## Features

- Create assignments with a title, course, work type, due date, estimated effort, and optional notes.
- Browse coursework grouped into overdue, due today, coming up, and completed. Items in each group are ordered by deadline.
- Search by title, course, work type, or notes and filter by completion status.
- Edit, complete, reopen, or delete an assignment. Deleting requires confirmation.
- See the weekly completion rate, remaining estimated effort, and completion by course. Weeks run Monday through Sunday.
- Keep coursework and completion status between launches. The app runs without an account.

## Platform and setup

The app uses Flutter and Dart. The project includes Android, iOS, and web runners. Use Flutter 3.47.9 with its bundled Dart SDK to match the tested configuration. For Android, set up Android Studio and an emulator or connect a device. For iOS, use macOS with Xcode and a simulator or device. Chrome is sufficient for the web preview.

- [Flutter setup](https://docs.flutter.dev/install)
- [Android setup](https://docs.flutter.dev/platform-integration/android/setup)
- [iOS setup](https://docs.flutter.dev/platform-integration/ios/setup)

From the repository root, run:

```sh
flutter pub get
flutter devices
flutter run -d <device-id>
```

For a browser preview, run `flutter run -d chrome`. Browser data belongs to the current origin. Use a fixed port to keep the same storage between development sessions, for example `flutter run -d chrome --web-port 8080`.

## Using Study Slate

Tap **New assignment** and enter a title, course, deadline, and estimated minutes. Select a work type and add any notes. After saving, open an assignment card to edit or delete it. Use the circle on the card to complete it, or switch to **Done** and tap the checkmark to reopen it. Open **Progress** to review your workload for the current week.

## Implementation and verification

A Flutter `ChangeNotifier` owns the assignment list and loading and saving states. The store encodes assignments as JSON and uses `SharedPreferencesAsync` for device-local persistence. The web build uses the browser's local storage. Uninstalling the app or clearing site data removes the saved planner.

```sh
flutter analyze
flutter test
```

The tests cover record round trips, completion status, and date boundaries. The main workflow was also exercised in Chrome at phone size, including validation, editing, deleting, and persistence after a reload.

GitHub Actions runs analysis, tests, and the Android debug build. The workflow uploads the APK as the `study-slate-android-debug` artifact. [Android checks](https://github.com/teehpayne/study-slate/actions)

## Credits

Built with Flutter, Dart, Material icons, and the Flutter team's shared_preferences plugin. [Flutter](https://flutter.dev/) · [shared_preferences](https://pub.dev/packages/shared_preferences)

OpenAI Codex assisted with implementation, verification, and demo preparation.
