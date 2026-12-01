# Comment List – Real-time Messaging App (BIM 493 – Assignment 3)

A Flutter messaging app built like the `Week08_CommentList` example: a
**Comment List** screen with an *Enter a comment* text field, a **Send** button
and the list of comments below it. The one additional feature is that it is
**real-time**: messages are stored in **Firebase Cloud Firestore**, so two
users on two different phones can message each other over the internet and
see each other's messages instantly.

## How it works

| Requirement | Location |
|---|---|
| Comment List screen (app bar, text field, Send button, comment list with icons) | `lib/screens/comment_list_screen.dart` |
| Firebase initialization | `lib/main.dart` (`Firebase.initializeApp()`) |
| Sending a message to Firestore | `CommentService.sendComment()` in `lib/services/comment_service.dart` |
| Real-time updates (listening with `snapshots()`) | `CommentService.watchComments()` + `StreamBuilder` in the screen |
| Message model | `lib/models/comment.dart` |
| Firestore security rules | `firestore.rules` |
| Widget tests (including a second user sending a message) | `test/widget_test.dart` |

Every message is a document in the `comments` collection:

```
comments/{autoId}
  text:      "Hello!"
  createdAt: <server timestamp>
```

The list is ordered by `createdAt`, so the oldest message is at the top and
the newest message is at the bottom, right above the keyboard area.

## Firebase setup (one time)

The app needs a Firebase project. The config file `google-services.json` is
specific to each Firebase project, so it has to be created once:

1. Open <https://console.firebase.google.com> and **Create a project**
   (Google Analytics is not needed).
2. In the project, click **Add app → Android** and enter the package name
   **`com.bim493.comment_list`**. Click **Register app**.
3. Download **`google-services.json`** and put it in **`android/app/`**
   (next to `build.gradle.kts`). The remaining "Add Firebase SDK" steps
   are already done in this project, so you can skip them.
4. Open **Firestore Database** from the left menu (under *Databases &
   Storage*, or under *Build* in older consoles) and click **Create
   database**. Pick a location, choose **Start in production mode** and
   create it.
5. Open the **Rules** tab of Firestore, replace the content with the content of
   [`firestore.rules`](firestore.rules) and click **Publish**.
   (The "test mode" rules stop working after 30 days, these rules do not.)

## Run

Open the `hw3` folder in Android Studio (Flutter plugin installed), start an
emulator and press **Run**, or from a terminal:

```bash
flutter pub get
flutter run
```

### Trying it with two users

Run the app on **two devices** at the same time (two emulators, or an
emulator and a phone). In Android Studio, create a second virtual device in
**Device Manager**, then in the device selector on the toolbar choose
**Select Multiple Devices…**, tick both devices and press **Run**. A message
sent on one device appears on the other one immediately.

## Tests

```bash
flutter test
```

The tests use an in-memory Firestore (`fake_cloud_firestore`), so they run
without a Firebase project.
