# Weather App (Flutter — MVC & Atmospheric Glass UI)

A modern Flutter weather application built with **MVC architecture** and a glassmorphic **Atmospheric Glass** UI featuring live Light & Dark mode switching, weather-reactive atmospheric gradients, and real-time weather data powered by the OpenWeatherMap API.

---

## Download APK

Download and install the latest Android release directly from this repository:

- **[Download Weather App v1.0.0 APK](releases/weather_app_v1.0.0.apk)** (`v1.0.0` • Android • ~56.9 MB)

> **Installation note:** On your Android device, open the downloaded `weather_app_v1.0.0.apk` file and allow installation from unknown sources if prompted.

---

## Screenshots

### Home & Search (Light & Dark Mode)

| Light Mode | Dark Mode |
| :---: | :---: |
| <img src="assets/screenshots/weather-home(light%20mode).jpeg" alt="Home Screen Light Mode" width="260" /> | <img src="assets/screenshots/weather-home(dark%20mode).jpeg" alt="Home Screen Dark Mode" width="260" /> |

### Loading & Weather Details (Light & Dark Mode)

| Loading | Weather Details (Light) | Weather Details (Dark) |
| :---: | :---: | :---: |
| <img src="assets/screenshots/loading.jpeg" alt="Loading Screen" width="240" /> | <img src="assets/screenshots/weather-details(light%20mode).jpeg" alt="Weather Details Light Mode" width="240" /> | <img src="assets/screenshots/weather-details(dark%20mode).jpeg" alt="Weather Details Dark Mode" width="240" /> |

---

## Features

- **Atmospheric Glass UI:** Frosted glass containers (`BackdropFilter`), Poppins typography, tabular numerals, and smooth micro-animations.
- **Light & Dark Mode:** Instant theme toggle available across all screens.
- **8 Weather-Reactive Themes:** Dynamic atmospheric backgrounds adapting to Clear Sky, Clear Night, Few Clouds, Cloudy, Rain, Thunderstorm, Snow, and Mist/Fog.
- **Quick Search Experience:** Recent searches history chips and one-tap popular city cards (`Kochi`, `London`, `Reykjavik`).
- **Detailed Weather Metrics:** Real-time temperature, humidity (`%`), wind speed (`km/h`), pressure (`hPa`), hourly strip, and 5-day forecast view.
- **Native Splash & Animated Intro:** Configured with `flutter_native_splash` and an animated splash screen.
- **Context-Aware Error Handling:** Distinct icons and clear, actionable messages for offline/no internet, timeouts, unknown cities, rate limits, and server issues.

---

## Architecture (MVC)

```text
lib/
├── main.dart                          # App entry point & WeatherControllerProvider wiring
├── constant/
│   ├── app_theme.dart                 # Light/Dark themes & 8 weather-reactive palettes
│   └── utils.dart                     # API key & shared constants
├── model/
│   ├── weather_class.dart             # WeatherClass data model (fromJson)
│   ├── weather_exception.dart         # Typed error model & user-friendly error messages
│   ├── api_service.dart               # OpenWeatherMap & city POST HTTP client
│   └── weather_repository.dart        # Data repository abstraction
├── controller/
│   └── weather_controller.dart        # ChangeNotifier controller & InheritedNotifier provider
└── view/
    ├── splash_screen.dart             # Animated splash screen
    ├── home_screen.dart               # City search, recent searches & popular cities
    ├── weather_loading_screen.dart    # Animated progress ring & linear progress card
    ├── weather_detail.dart            # Weather-reactive details, metrics & forecast
    ├── weather_error.dart             # Context-aware error screen with Retry & Cancel
    └── widget/
        ├── glass_widgets.dart         # Reusable GlassContainer, GlassIconButton & badges
        └── snack_bar.dart             # Frosted glass validation snackbar
```

---

## Getting Started

1. **Install dependencies:**
   ```bash
   flutter pub get
   ```
2. **Run the app:**
   ```bash
   flutter run
   ```
3. **Run unit & widget tests:**
   ```bash
   flutter test
   ```
4. **Build release APK:**
   ```bash
   flutter build apk --release
   ```
