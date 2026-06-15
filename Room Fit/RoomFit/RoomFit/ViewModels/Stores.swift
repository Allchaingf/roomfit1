import SwiftUI
import Combine
import UserNotifications

// MARK: - ProjectStore
class ProjectStore: ObservableObject {
    @Published var projects: [RFProject] = []

    private let key = "rf_projects"

    init() { load() }

    func load() {
        guard let data = UserDefaults.standard.data(forKey: key),
              let decoded = try? JSONDecoder().decode([RFProject].self, from: data) else {
            projects = sampleProjects()
            return
        }
        projects = decoded
    }

    func save() {
        if let encoded = try? JSONEncoder().encode(projects) {
            UserDefaults.standard.set(encoded, forKey: key)
        }
    }

    func add(_ project: RFProject) {
        projects.insert(project, at: 0)
        save()
    }

    func update(_ project: RFProject) {
        if let idx = projects.firstIndex(where: { $0.id == project.id }) {
            projects[idx] = project
            save()
        }
    }

    func delete(_ project: RFProject) {
        projects.removeAll { $0.id == project.id }
        save()
    }

    func archive(_ project: RFProject) {
        if let idx = projects.firstIndex(where: { $0.id == project.id }) {
            projects[idx].isArchived.toggle()
            save()
        }
    }

    var activeProjects: [RFProject] { projects.filter { !$0.isArchived } }
    var archivedProjects: [RFProject] { projects.filter { $0.isArchived } }

    private func sampleProjects() -> [RFProject] {
        [
            RFProject(name: "Living Room Renovation", objectType: "Apartment", address: "Flat 4B", startDate: Date(), notes: "Main priority: sofa fit"),
            RFProject(name: "Bedroom Redesign", objectType: "House", address: "Master Bedroom", startDate: Date(), notes: "Wardrobe and bed placement")
        ]
    }
}

// MARK: - RoomStore
class RoomStore: ObservableObject {
    @Published var rooms: [RFRoom] = []
    @Published var layouts: [RFLayout] = []

    private let roomsKey = "rf_rooms"
    private let layoutsKey = "rf_layouts"

    init() { load() }

    func load() {
        if let data = UserDefaults.standard.data(forKey: roomsKey),
           let decoded = try? JSONDecoder().decode([RFRoom].self, from: data) {
            rooms = decoded
        }
        if let data = UserDefaults.standard.data(forKey: layoutsKey),
           let decoded = try? JSONDecoder().decode([RFLayout].self, from: data) {
            layouts = decoded
        }
    }

    func saveRooms() {
        if let encoded = try? JSONEncoder().encode(rooms) {
            UserDefaults.standard.set(encoded, forKey: roomsKey)
        }
    }

    func saveLayouts() {
        if let encoded = try? JSONEncoder().encode(layouts) {
            UserDefaults.standard.set(encoded, forKey: layoutsKey)
        }
    }

    func addRoom(_ room: RFRoom) {
        rooms.insert(room, at: 0)
        saveRooms()
    }

    func updateRoom(_ room: RFRoom) {
        if let idx = rooms.firstIndex(where: { $0.id == room.id }) {
            rooms[idx] = room
            saveRooms()
        }
    }

    func deleteRoom(_ room: RFRoom) {
        rooms.removeAll { $0.id == room.id }
        saveRooms()
    }

    func rooms(for projectId: UUID) -> [RFRoom] {
        rooms.filter { $0.projectId == projectId }
    }

    func addLayout(_ layout: RFLayout) {
        layouts.removeAll { $0.roomId == layout.roomId && $0.name == layout.name }
        layouts.insert(layout, at: 0)
        saveLayouts()
    }

    func updateLayout(_ layout: RFLayout) {
        if let idx = layouts.firstIndex(where: { $0.id == layout.id }) {
            layouts[idx] = layout
            saveLayouts()
        }
    }

    func layouts(for roomId: UUID) -> [RFLayout] {
        layouts.filter { $0.roomId == roomId }
    }
}

// MARK: - FurnitureStore
class FurnitureStore: ObservableObject {
    @Published var library: [RFFurniture] = []

    private let key = "rf_furniture_library"

    init() { load() }

    func load() {
        if let data = UserDefaults.standard.data(forKey: key),
           let decoded = try? JSONDecoder().decode([RFFurniture].self, from: data) {
            library = decoded
        } else {
            library = defaultLibrary()
        }
    }

    func save() {
        if let encoded = try? JSONEncoder().encode(library) {
            UserDefaults.standard.set(encoded, forKey: key)
        }
    }

    func add(_ furniture: RFFurniture) {
        library.append(furniture)
        save()
    }

    func delete(_ furniture: RFFurniture) {
        library.removeAll { $0.id == furniture.id }
        save()
    }

    private func defaultLibrary() -> [RFFurniture] {
        [
            RFFurniture(name: "3-Seat Sofa", width: 220, height: 85, depth: 95, color: "#3B82F6", category: .sofa),
            RFFurniture(name: "Double Bed", width: 160, height: 50, depth: 200, color: "#60A5FA", category: .bed),
            RFFurniture(name: "Wardrobe 2-door", width: 120, height: 220, depth: 60, color: "#475569", category: .wardrobe),
            RFFurniture(name: "Dining Table", width: 140, height: 76, depth: 80, color: "#F97316", category: .table),
            RFFurniture(name: "Armchair", width: 85, height: 80, depth: 85, color: "#22C55E", category: .chair),
            RFFurniture(name: "Desk", width: 140, height: 76, depth: 70, color: "#8B5CF6", category: .desk)
        ]
    }
}

// MARK: - TaskStore
class TaskStore: ObservableObject {
    @Published var tasks: [RFTask] = []

    private let key = "rf_tasks"

    init() { load() }

    func load() {
        guard let data = UserDefaults.standard.data(forKey: key),
              let decoded = try? JSONDecoder().decode([RFTask].self, from: data) else { return }
        tasks = decoded
    }

    func save() {
        if let encoded = try? JSONEncoder().encode(tasks) {
            UserDefaults.standard.set(encoded, forKey: key)
        }
    }

    func add(_ task: RFTask) {
        tasks.insert(task, at: 0)
        save()
    }

    func update(_ task: RFTask) {
        if let idx = tasks.firstIndex(where: { $0.id == task.id }) {
            tasks[idx] = task
            save()
        }
    }

    func delete(_ task: RFTask) {
        tasks.removeAll { $0.id == task.id }
        save()
    }

    func toggleDone(_ task: RFTask) {
        if let idx = tasks.firstIndex(where: { $0.id == task.id }) {
            tasks[idx].isDone.toggle()
            save()
        }
    }

    var todayTasks: [RFTask] {
        let cal = Calendar.current
        return tasks.filter {
            guard let due = $0.dueDate else { return false }
            return cal.isDateInToday(due) && !$0.isDone
        }
    }

    var overdueTasks: [RFTask] {
        tasks.filter { $0.isOverdue }
    }
}

// MARK: - PhotoStore
class PhotoStore: ObservableObject {
    @Published var photos: [RFPhoto] = []

    private let key = "rf_photos"

    init() { load() }

    func load() {
        guard let data = UserDefaults.standard.data(forKey: key),
              let decoded = try? JSONDecoder().decode([RFPhoto].self, from: data) else { return }
        photos = decoded
    }

    func save() {
        if let encoded = try? JSONEncoder().encode(photos) {
            UserDefaults.standard.set(encoded, forKey: key)
        }
    }

    func add(_ photo: RFPhoto) {
        photos.insert(photo, at: 0)
        save()
    }

    func delete(_ photo: RFPhoto) {
        photos.removeAll { $0.id == photo.id }
        save()
    }

    func photos(for category: RFPhoto.PhotoCategory) -> [RFPhoto] {
        photos.filter { $0.category == category }
    }
}

// MARK: - RecordStore
class RecordStore: ObservableObject {
    @Published var records: [RFRecord] = []

    private let key = "rf_records"

    init() { load() }

    func load() {
        guard let data = UserDefaults.standard.data(forKey: key),
              let decoded = try? JSONDecoder().decode([RFRecord].self, from: data) else { return }
        records = decoded
    }

    func save() {
        if let encoded = try? JSONEncoder().encode(records) {
            UserDefaults.standard.set(encoded, forKey: key)
        }
    }

    func add(_ record: RFRecord) {
        records.insert(record, at: 0)
        save()
    }

    func update(_ record: RFRecord) {
        if let idx = records.firstIndex(where: { $0.id == record.id }) {
            records[idx] = record
            save()
        }
    }

    func delete(_ record: RFRecord) {
        records.removeAll { $0.id == record.id }
        save()
    }
}

// MARK: - Notification Manager
class NotificationManager: ObservableObject {
    static let shared = NotificationManager()

    func requestPermission(completion: @escaping (Bool) -> Void) {
        UNUserNotificationCenter.current().requestAuthorization(options: [.alert, .badge, .sound]) { granted, _ in
            DispatchQueue.main.async { completion(granted) }
        }
    }

    func schedule(notification: RFNotification) {
        let content = UNMutableNotificationContent()
        content.title = notification.title
        content.body = notification.body
        content.sound = .default

        let components = Calendar.current.dateComponents([.year, .month, .day, .hour, .minute], from: notification.scheduledDate)
        let trigger = UNCalendarNotificationTrigger(dateMatching: components, repeats: false)
        let request = UNNotificationRequest(identifier: notification.id.uuidString, content: content, trigger: trigger)

        UNUserNotificationCenter.current().add(request)
    }

    func scheduleWeekly(title: String, body: String, weekday: Int, hour: Int) {
        let content = UNMutableNotificationContent()
        content.title = title
        content.body = body
        content.sound = .default

        var components = DateComponents()
        components.weekday = weekday
        components.hour = hour
        let trigger = UNCalendarNotificationTrigger(dateMatching: components, repeats: true)
        let request = UNNotificationRequest(identifier: "weekly_check", content: content, trigger: trigger)
        UNUserNotificationCenter.current().add(request)
    }

    func cancel(id: String) {
        UNUserNotificationCenter.current().removePendingNotificationRequests(withIdentifiers: [id])
    }

    func cancelAll() {
        UNUserNotificationCenter.current().removeAllPendingNotificationRequests()
    }
}
