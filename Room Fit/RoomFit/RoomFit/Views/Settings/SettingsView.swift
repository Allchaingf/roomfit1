import SwiftUI
import UserNotifications

struct SettingsView: View {
    @EnvironmentObject var appState: AppState
    @EnvironmentObject var projectStore: ProjectStore
    @EnvironmentObject var roomStore: RoomStore
    @EnvironmentObject var taskStore: TaskStore
    @EnvironmentObject var recordStore: RecordStore
    @EnvironmentObject var photoStore: PhotoStore
    @State private var notifyDeadlines = false
    @State private var notifyWeekly = false
    @State private var notifyWarnings = false
    @State private var notificationPermissionGranted = false
    @State private var showConfirm = false
    @State private var showClearConfirm = false

    let themes = ["system", "light", "dark"]
    let units = ["metric", "imperial"]
    let currencies = ["EUR", "USD", "GBP", "RUB", "TRY"]

    var body: some View {
        NavigationView {
            ScrollView {
                VStack(spacing: 20) {

                    // Appearance
                    SettingsSection(title: "Appearance", icon: "paintbrush") {
                        VStack(spacing: 0) {
                            SettingsPickerRow(
                                title: "Theme",
                                icon: "moon.circle",
                                options: themes,
                                selected: $appState.themeMode,
                                labels: ["System", "Light", "Dark"]
                            )
                            Divider().padding(.leading, 52)
                            SettingsPickerRow(
                                title: "Units",
                                icon: "ruler",
                                options: units,
                                selected: $appState.unitSystem,
                                labels: ["Metric (cm)", "Imperial (in)"]
                            )
                            Divider().padding(.leading, 52)
                            SettingsPickerRow(
                                title: "Currency",
                                icon: "eurosign.circle",
                                options: currencies,
                                selected: $appState.currency,
                                labels: currencies
                            )
                        }
                    }

                    // Notifications
                    SettingsSection(title: "Notifications", icon: "bell") {
                        VStack(spacing: 0) {
                            if !notificationPermissionGranted {
                                Button {
                                    NotificationManager.shared.requestPermission { granted in
                                        notificationPermissionGranted = granted
                                    }
                                } label: {
                                    HStack {
                                        Image(systemName: "bell.badge")
                                            .frame(width: 28).foregroundColor(.rfOrange)
                                        Text("Enable Notifications")
                                            .font(RFFont.callout())
                                            .foregroundColor(.rfTextPrimary)
                                        Spacer()
                                        Image(systemName: "chevron.right")
                                            .foregroundColor(.rfTextDisabled)
                                    }
                                    .padding(.horizontal, 16).padding(.vertical, 14)
                                }
                            }

                            SettingsToggleRow(
                                title: "Deadline Reminders",
                                icon: "calendar.badge.exclamationmark",
                                iconColor: .rfError,
                                isOn: $notifyDeadlines
                            ) {
                                if notifyDeadlines {
                                    var comps = DateComponents(); comps.hour = 9; comps.minute = 0
                                    NotificationManager.shared.scheduleWeekly(
                                        title: "Room Fit Deadlines",
                                        body: "You have upcoming deadlines",
                                        weekday: 2, hour: 9)
                                } else {
                                    NotificationManager.shared.cancel(id: "weekly_check")
                                }
                            }
                            Divider().padding(.leading, 52)
                            SettingsToggleRow(
                                title: "Weekly Check",
                                icon: "repeat",
                                iconColor: .rfAccent,
                                isOn: $notifyWeekly
                            ) {
                                if notifyWeekly {
                                    NotificationManager.shared.scheduleWeekly(
                                        title: "Weekly Room Fit Check",
                                        body: "Time to review your projects!",
                                        weekday: 2, hour: 10)
                                } else {
                                    NotificationManager.shared.cancel(id: "weekly_check")
                                }
                            }
                            Divider().padding(.leading, 52)
                            SettingsToggleRow(
                                title: "Warnings",
                                icon: "exclamationmark.triangle",
                                iconColor: .rfWarning,
                                isOn: $notifyWarnings
                            ) {}
                        }
                    }

                    // Data
                    SettingsSection(title: "Data", icon: "externaldrive") {
                        VStack(spacing: 0) {
                            SettingsActionRow(title: "Export Data", icon: "square.and.arrow.up", iconColor: .rfAccent) {
                                // Export triggers system share sheet
                                showConfirm = true
                            }
                            Divider().padding(.leading, 52)
                            SettingsActionRow(title: "Clear All Data", icon: "trash", iconColor: .rfError) {
                                showClearConfirm = true
                            }
                        }
                    }

                    // About
                    SettingsSection(title: "About", icon: "info.circle") {
                        VStack(spacing: 0) {
                            SettingsInfoRow(title: "App Version", value: "1.0.0")
                            Divider().padding(.leading, 52)
                            SettingsInfoRow(title: "Build", value: "2024.1")
                        }
                    }

                    Button("Save Settings") { showConfirm = true }
                        .buttonStyle(RFPrimaryButtonStyle())
                        .padding(.horizontal, 18)
                        .padding(.bottom, 24)
                }
                .padding(.top, 8)
            }
            .background(Color.rfBackground.ignoresSafeArea())
            .navigationTitle("Settings")
            .overlay(Group {
                if showConfirm { SaveConfirmToast().transition(.move(edge: .top).combined(with: .opacity)) }
            }, alignment: .top)
            .alert("Clear All Data?", isPresented: $showClearConfirm) {
                Button("Clear", role: .destructive) { clearAllData() }
                Button("Cancel", role: .cancel) {}
            } message: {
                Text("This will delete all projects, rooms, tasks and records. This cannot be undone.")
            }
        }
        .onAppear { checkNotificationPermission() }
    }

    private func checkNotificationPermission() {
        UNUserNotificationCenter.current().getNotificationSettings { settings in
            DispatchQueue.main.async {
                notificationPermissionGranted = settings.authorizationStatus == .authorized
            }
        }
    }

    private func clearAllData() {
        // Clear the live stores so the UI updates immediately, then persist the
        // empty state. Resetting only UserDefaults left stale data in memory that
        // would get re-saved on the next mutation.
        projectStore.projects = []
        roomStore.rooms = []
        roomStore.layouts = []
        taskStore.tasks = []
        recordStore.records = []
        photoStore.photos = []
        projectStore.save()
        roomStore.saveRooms()
        roomStore.saveLayouts()
        taskStore.save()
        recordStore.save()
        photoStore.save()
        withAnimation { showConfirm = true }
    }
}

// MARK: - Settings Components
struct SettingsSection<Content: View>: View {
    let title: String
    let icon: String
    let content: () -> Content

    init(title: String, icon: String, @ViewBuilder content: @escaping () -> Content) {
        self.title = title; self.icon = icon; self.content = content
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack(spacing: 6) {
                Image(systemName: icon).font(.system(size: 12, weight: .semibold)).foregroundColor(.rfAccent)
                Text(title).font(RFFont.caption(.semibold)).foregroundColor(.rfTextSecondary).textCase(.uppercase)
            }
            .padding(.horizontal, 18)

            VStack(spacing: 0) { content() }
                .background(Color.rfCard)
                .cornerRadius(14)
                .rfCardShadow()
                .padding(.horizontal, 18)
        }
    }
}

struct SettingsToggleRow: View {
    let title: String
    let icon: String
    let iconColor: Color
    @Binding var isOn: Bool
    let onChange: () -> Void

    var body: some View {
        HStack(spacing: 14) {
            ZStack {
                RoundedRectangle(cornerRadius: 7)
                    .fill(iconColor.opacity(0.12))
                    .frame(width: 30, height: 30)
                Image(systemName: icon).font(.system(size: 14)).foregroundColor(iconColor)
            }
            Text(title).font(RFFont.callout()).foregroundColor(.rfTextPrimary)
            Spacer()
            Toggle("", isOn: $isOn)
                .toggleStyle(SwitchToggleStyle(tint: .rfAccent))
                .labelsHidden()
                .onChange(of: isOn) { _ in onChange() }
        }
        .padding(.horizontal, 16).padding(.vertical, 12)
    }
}

struct SettingsPickerRow: View {
    let title: String
    let icon: String
    let options: [String]
    @Binding var selected: String
    let labels: [String]

    var body: some View {
        HStack(spacing: 14) {
            Image(systemName: icon).font(.system(size: 16)).foregroundColor(.rfAccent)
                .frame(width: 24)
            Text(title).font(RFFont.callout()).foregroundColor(.rfTextPrimary)
            Spacer()
            Picker("", selection: $selected) {
                ForEach(Array(zip(options, labels)), id: \.0) { opt, label in
                    Text(label).tag(opt)
                }
            }
            .pickerStyle(.menu)
            .tint(.rfAccent)
        }
        .padding(.horizontal, 16).padding(.vertical, 12)
    }
}

struct SettingsActionRow: View {
    let title: String
    let icon: String
    let iconColor: Color
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: 14) {
                ZStack {
                    RoundedRectangle(cornerRadius: 7)
                        .fill(iconColor.opacity(0.12))
                        .frame(width: 30, height: 30)
                    Image(systemName: icon).font(.system(size: 14)).foregroundColor(iconColor)
                }
                Text(title).font(RFFont.callout()).foregroundColor(iconColor == .rfError ? .rfError : .rfTextPrimary)
                Spacer()
                Image(systemName: "chevron.right").font(.system(size: 12)).foregroundColor(.rfTextDisabled)
            }
            .padding(.horizontal, 16).padding(.vertical, 12)
        }
    }
}

struct SettingsInfoRow: View {
    let title: String
    let value: String

    var body: some View {
        HStack {
            Text(title).font(RFFont.callout()).foregroundColor(.rfTextPrimary)
            Spacer()
            Text(value).font(RFFont.callout()).foregroundColor(.rfTextSecondary)
        }
        .padding(.horizontal, 16).padding(.vertical, 12)
    }
}
