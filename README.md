# FoodWise

FoodWise is a Flutter Android app for tracking food, expiration dates and waste. It follows the six screens in [foodwise-spec.pdf](foodwise-spec.pdf) and the database and HTTP patterns from the two class examples.

## Windows classroom demo

Extract **FoodWise-Classroom.zip** and double-click **Open FoodWise.cmd** in the extracted folder. Keep the terminal open. The demo serves the Flutter app at http://127.0.0.1:47826/ on this computer only. Close the tab and press Ctrl+C in the terminal when finished.

The demo starts in English. Switch to Armenian in Settings. Browser storage is separate from Android SQLite and stays in the same browser profile. The six screens and navigation follow specification Sections 1 and 2. For the Section 3 add, edit, discard and delete actions, follow steps 1 through 4 below. Reminders require Android. Ingredient suggestions use the internet. Both interface languages and the dram symbol work offline with Noto Sans Armenian in `assets/fonts/` under the included SIL Open Font License.

### Practice with sample food

Choose your language in Settings, then enable **Classroom demo**. The app creates six practice items and nine completed entries in memory. Use **Exit demo** or reload to return to saved data. Editing, deleting and clearing practice food only affect that session. Dark mode and language preferences persist.

Home and My Food use labeled badges for overdue, today, one to three days, and later dates. In Statistics, select **Used** or **Wasted** to see the top three foods and their shares in that group. The samples start with six used, three wasted and 2,880 AMD saved. See the Section 1 screens and Section 3 rules 8 and 9 for the two outcomes.

To rebuild from a clean checkout with Flutter on PATH, run `flutter pub get`, then `flutter build web --release --no-web-resources-cdn` and open `tool\Open FoodWise.cmd`. For distribution, commit changes first and run `.\tool\package_demo.ps1` in PowerShell with Git installed. The ZIP includes the committed source and the web build. Web startup files live in `web/`, Android icons in `android/app/src/main/res/drawable/`, widget tests in `test/` and database tests in `integration_test/`. Use `dart format lib test integration_test tool` for Dart files.

## Run Android from Windows

Use Flutter 3.50.3 with its bundled Dart SDK, Android SDK Platform 36, JDK 17, and an Android emulator or USB-connected phone. Add Flutter's `bin` to PATH. In PowerShell, open the folder containing `pubspec.yaml` and run the following.

```powershell
flutter doctor -v
flutter pub get
flutter devices
flutter run
```

If several devices are listed, use `flutter run -d DEVICE_ID`. The first build needs internet access for package downloads. The app creates `foodwise.db` automatically on the device. No SQL import, database login or separate server is needed. Each device starts with its own empty inventory. Prior server records are not imported.

Armenian is the default language. Choose **Կարգավորումներ → Լեզու → English** to switch.

## How the class examples map to FoodWise

| Class example | FoodWise file | What to show |
| --- | --- | --- |
| Student model | [food.dart](lib/models/food.dart) | `toMap()` prepares a SQLite row and `Food.fromMap()` reads it. |
| Student database helper | [database_helper.dart](lib/database/database_helper.dart) | `sqflite` and `path` open the database. The helper creates the table and handles insert, read, update and delete operations. |
| Student screen | [food_form.dart](lib/screens/food_form.dart), [details.dart](lib/screens/details.dart) | One validated form supports add and edit. Deletion requires confirmation. The PDF places the form on its own screen. |
| Weather service | [ingredient_service.dart](lib/services/ingredient_service.dart) | `http.get()` fetches JSON, checks the response status and decodes the list. |
| Weather model and screen | [ingredient.dart](lib/models/ingredient.dart), [ingredient_picker.dart](lib/widgets/ingredient_picker.dart) | `Ingredient.fromJson()` reads each name. The dialog uses `setState()` for loading, results and errors. |

[main.dart](lib/main.dart) starts the application. [dashboard.dart](lib/screens/dashboard.dart) coordinates navigation and refreshes food data after changes. The six screens live in `lib/screens/`. Shared controls are in `lib/widgets/`, and bilingual labels are in `lib/localization/strings.dart`.

## Classroom demo

1. On Home, tap Add food. Type a name in either language or tap the globe icon for English ingredient suggestions from [TheMealDB](https://www.themealdb.com/api.php). Search happens locally after downloading the list. The request contains no inventory data. Dismiss the dialog to keep entering food offline.
2. On a fresh installation, add milk priced at 125.50 AMD, bread without a price and fruit priced at 50 AMD. Set dates within three days. Restart the app to demonstrate persistence.
3. In My Food, search by name and filter by storage location. Edit the quantity. Cancel a deletion and verify that the item remains.
4. Mark milk and bread as used and fruit as wasted. The active list becomes empty. Statistics shows two used (67%), one wasted (33%) and 125.50 AMD in estimated savings.
5. In Settings, choose one day before expiration and a time several minutes ahead. Enable reminders, allow notifications and add an item expiring tomorrow. Android can delay inexact notifications. Past reminder times are skipped.
6. Only on disposable data, confirm Delete all data. This clears inventory and history and cancels reminders. Language and reminder settings stay on the device.

## Calculation rules

Home includes overdue items and items expiring through the third day. Used and wasted items retain a completion date. Statistics covers today and the previous 29 local calendar days. Each saved item counts once. Deletion adds no history event. Waste is grouped by food name.

Savings use the total recorded price of used items. Prices are stored as integer hundredths of a dram. A missing price is distinct from a recorded zero. If no used items have prices, the screen displays a message instead of a monetary estimate.

## Checks

```powershell
dart tool/check_models.dart
flutter analyze
flutter test
flutter test integration_test/database_test.dart
flutter build apk --debug
```

The model checks require only Dart. The integration test needs an Android device or emulator and uses a separate `foodwise_test.db` file. The debug APK is generated under `build/app/outputs/flutter-apk/`.

## Classroom verification

[Home screen](docs/home.png) shows the Section 1 layout. Section 2 covers navigation. Section 3 rules 3 and 6 cover opening a blank form and saving required fields. Rules 4 and 5 cover details and editing. Rules 8, 9 and 10 distinguish using, discarding and deleting food.
