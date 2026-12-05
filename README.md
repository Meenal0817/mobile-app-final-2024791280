# Kitchen Compass (Recipe Explorer)

Mobile App Design (Flutter), Semester 2026-2 — Final Project

- **Name:** Thapa Meenal
- **Student ID:** 2024791280
- **App name:** Kitchen Compass
- **Flutter version:** Flutter 3.50.1 (stable channel, Dart 3.14.0)

A Flutter app that lets you browse recipes by category, search for meals, read the
full recipe and save favorites on the device. Data comes from
[TheMealDB](https://www.themealdb.com/api.php).

## Features

1. Home screen: grid of all categories (image + name)
2. Meal list: meals of a category with thumbnail and name
3. Meal detail: image, name, category, area, ingredients with measures, instructions
4. Search by meal name, with a clear "not found" message
5. Favorites: heart icon on the detail screen; saved with `shared_preferences`
   and still there after restarting the app
6. Bottom navigation bar: Home, Search, Favorites
7. Loading indicator, readable error message and Retry button (no crashes without internet)

Personalization: own app name, own color theme (`ThemeData`, seed color in `main.dart`),
About dialog with name, student ID and photo (info icon in the app bar).

### Optional extensions implemented
- Random Meal button (dice icon in the app bar)
- Dark mode switch (app bar)
- Pull-to-refresh on the Home and Meal list screens

## Project structure

```
lib/
  main.dart                      app, theme, bottom navigation
  config.dart                    app name, student name and ID
  models/    category.dart, meal.dart
  services/  meal_api.dart (all API calls), favorites_storage.dart
  screens/   home, meal_list, meal_detail, search, favorites
  widgets/   meal_card, error_view, about_dialog
```

## How to run

```bash
git clone <this repository>
cd <folder>
bash setup.sh        # only if android/ and ios/ folders are missing
flutter pub get
flutter run
```

Use an Android emulator (Android Studio > Device Manager) or an iOS simulator with internet access.

## Screenshots

Add at least three screenshots to a `screenshots/` folder and link them here:

![Home](screenshots/home.png)
![Detail](screenshots/detail.png)
![Favorites](screenshots/favorites.png)
