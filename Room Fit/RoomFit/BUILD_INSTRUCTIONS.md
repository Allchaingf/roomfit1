# RoomFit iOS App — Build Instructions

## Project Setup in Xcode

1. Open Xcode → File → New → Project → iOS App
2. Product Name: **RoomFit**
3. Bundle ID: **com.yourname.roomfit**
4. Interface: **SwiftUI**
5. Language: **Swift**
6. Minimum Deployment Target: **iOS 14.0**

## Add All Source Files

Copy all `.swift` files from this archive into the project, maintaining the folder structure shown below.
In Xcode's project navigator, right-click each folder and use "Add Files to RoomFit".

## File Structure

```
RoomFit/
├── App/
│   ├── RoomFitApp.swift      ← @main entry point
│   ├── RootView.swift        ← splash/onboarding/main router
│   └── AppState.swift        ← global @EnvironmentObject
├── Models/
│   └── Models.swift          ← all data structs
├── ViewModels/
│   └── Stores.swift          ← all ObservableObject stores
├── Utils/
│   ├── DesignSystem.swift    ← colors, fonts, button styles
│   └── FitCheckAnalyzer.swift ← geometry analysis logic
├── Components/
│   └── Components.swift      ← reusable UI components
├── Views/
│   ├── MainTabView.swift
│   ├── Splash/
│   │   └── SplashView.swift
│   ├── Onboarding/
│   │   └── OnboardingViews.swift
│   ├── Dashboard/
│   │   └── DashboardView.swift
│   ├── Projects/
│   │   └── ProjectsView.swift
│   ├── Rooms/
│   │   └── RoomsView.swift
│   ├── FitCheck/
│   │   └── FitCheckView.swift
│   ├── Tasks/
│   │   └── TasksAndMoreViews.swift   ← Tasks, Records, Reports, Photos
│   └── Settings/
│       └── SettingsView.swift
```

## Capabilities Required (Xcode → Signing & Capabilities)

- **Push Notifications** — for UNUserNotificationCenter
- **Photo Library Usage** — add to Info.plist:
  - `NSPhotoLibraryUsageDescription` → "Room Fit needs photo access to document room states."
  - `NSCameraUsageDescription` → "Room Fit needs camera access to take room photos."

## No SPM Dependencies

This project uses **zero external dependencies**. All functionality is built with:
- SwiftUI
- Foundation
- UserNotifications
- UIKit (for UIImagePickerController, UIActivityViewController)

## App Flow

```
Launch
  ↓
SplashView (2.6s animated)
  ↓
[First launch?]
  YES → OnboardingContainerView (3 screens, stored in @AppStorage)
  NO  → MainTabView
  ↓
MainTabView (5 tabs):
  Dashboard | Projects | Fit Check | Tasks | Settings
```

## Key Features

- **Fit Check Canvas**: Drag furniture on a 2D room plan, rotate pieces, automatic door clearance and overlap detection with scored results
- **Projects → Rooms → Layouts** hierarchy, all persisted via UserDefaults + JSONEncoder
- **Tasks** with priority, due dates, overdue detection
- **Photos** with 4 categories (Before/Problem/Progress/After)
- **Records** for measurements, issues, notes, purchases
- **Reports** with charts and share sheet export
- **Settings**: theme switching (light/dark/system), units, currency, notification toggles all fully wired

## Theme Switching

Theme is applied at the root WindowGroup level via `.preferredColorScheme(appState.colorScheme)` and persisted with `@AppStorage("themeMode")`. Changes take effect immediately app-wide.
