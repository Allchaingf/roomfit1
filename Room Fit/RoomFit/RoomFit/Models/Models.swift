import SwiftUI
import Foundation

// MARK: - Project
struct RFProject: Identifiable, Codable {
    var id: UUID = UUID()
    var name: String
    var objectType: String
    var address: String
    var startDate: Date
    var notes: String
    var isArchived: Bool = false
    var createdAt: Date = Date()
    var updatedAt: Date = Date()

    var statusColor: String {
        isArchived ? "#94A3B8" : "#22C55E"
    }
    var statusLabel: String {
        isArchived ? "Archived" : "Active"
    }
}

// MARK: - Room
struct RFRoom: Identifiable, Codable {
    var id: UUID = UUID()
    var projectId: UUID
    var name: String
    var floor: Int
    var area: Double
    var notes: String
    var photoData: Data?
    var createdAt: Date = Date()
    var recordCount: Int = 0
}

// MARK: - Furniture
struct RFFurniture: Identifiable, Codable {
    var id: UUID = UUID()
    var name: String
    var width: Double  // cm
    var height: Double // cm
    var depth: Double  // cm
    var x: Double = 0
    var y: Double = 0
    var rotation: Double = 0 // degrees
    var color: String = "#3B82F6"
    var category: FurnitureCategory = .sofa

    enum FurnitureCategory: String, Codable, CaseIterable {
        case sofa = "Sofa"
        case bed = "Bed"
        case table = "Table"
        case chair = "Chair"
        case wardrobe = "Wardrobe"
        case desk = "Desk"
        case other = "Other"

        var icon: String {
            switch self {
            case .sofa: return "sofa"
            case .bed: return "bed.double"
            case .table: return "table.furniture"
            case .chair: return "chair"
            case .wardrobe: return "cabinet"
            case .desk: return "desktopcomputer"
            case .other: return "cube"
            }
        }
    }

    var footprint: CGSize {
        CGSize(width: width, height: depth)
    }
}

// MARK: - Layout
struct RFLayout: Identifiable, Codable {
    var id: UUID = UUID()
    var roomId: UUID
    var name: String
    var roomWidth: Double  // cm
    var roomHeight: Double // cm
    var doorX: Double
    var doorY: Double
    var doorWidth: Double
    var doorWall: DoorWall = .bottom
    var furniture: [RFFurniture] = []
    var createdAt: Date = Date()

    enum DoorWall: String, Codable, CaseIterable {
        case top = "Top"
        case bottom = "Bottom"
        case left = "Left"
        case right = "Right"
    }

    var fitCheckResult: FitCheckResult {
        FitCheckAnalyzer.analyze(layout: self)
    }
}

// MARK: - Fit Check Result
struct FitCheckResult {
    var blockedDoor: Bool
    var narrowPassages: [PassageWarning]
    var overlapCount: Int
    var outOfBoundsCount: Int
    var score: Int // 0-100

    var statusLabel: String {
        if score >= 80 { return "Good Fit" }
        if score >= 50 { return "Issues Found" }
        return "Poor Fit"
    }
    var statusColor: Color {
        if score >= 80 { return .rfSuccess }
        if score >= 50 { return .rfWarning }
        return .rfError
    }
}

struct PassageWarning: Identifiable {
    var id: UUID = UUID()
    var description: String
    var severity: Severity
    enum Severity { case warning, error }
}

// MARK: - Record
struct RFRecord: Identifiable, Codable {
    var id: UUID = UUID()
    var title: String
    var roomId: UUID?
    var projectId: UUID
    var date: Date
    var category: RecordCategory
    var value: String
    var comment: String
    var photoData: Data?
    var status: RecordStatus = .open
    var createdAt: Date = Date()

    enum RecordCategory: String, Codable, CaseIterable {
        case measurement = "Measurement"
        case issue = "Issue"
        case note = "Note"
        case purchase = "Purchase"
        case inspection = "Inspection"

        var icon: String {
            switch self {
            case .measurement: return "ruler"
            case .issue: return "exclamationmark.triangle"
            case .note: return "note.text"
            case .purchase: return "cart"
            case .inspection: return "checkmark.seal"
            }
        }
        var color: String {
            switch self {
            case .measurement: return "#3B82F6"
            case .issue: return "#EF4444"
            case .note: return "#F97316"
            case .purchase: return "#22C55E"
            case .inspection: return "#60A5FA"
            }
        }
    }

    enum RecordStatus: String, Codable, CaseIterable {
        case open = "Open"
        case inProgress = "In Progress"
        case done = "Done"

        var color: Color {
            switch self {
            case .open: return .rfWarning
            case .inProgress: return .rfAccent
            case .done: return .rfSuccess
            }
        }
    }
}

// MARK: - Task
struct RFTask: Identifiable, Codable {
    var id: UUID = UUID()
    var title: String
    var projectId: UUID?
    var roomId: UUID?
    var dueDate: Date?
    var isDone: Bool = false
    var priority: Priority = .medium
    var notes: String = ""
    var createdAt: Date = Date()

    enum Priority: String, Codable, CaseIterable {
        case low = "Low"
        case medium = "Medium"
        case high = "High"

        var color: Color {
            switch self {
            case .low: return .rfSuccess
            case .medium: return .rfWarning
            case .high: return .rfError
            }
        }
    }

    var isOverdue: Bool {
        guard let due = dueDate, !isDone else { return false }
        return due < Date()
    }
}

// MARK: - Photo
struct RFPhoto: Identifiable, Codable {
    var id: UUID = UUID()
    var projectId: UUID?
    var roomId: UUID?
    var category: PhotoCategory
    var imageData: Data
    var caption: String
    var createdAt: Date = Date()

    enum PhotoCategory: String, Codable, CaseIterable {
        case before = "Before"
        case problem = "Problem"
        case progress = "Progress"
        case after = "After"

        var color: Color {
            switch self {
            case .before: return .rfAccentSoft
            case .problem: return .rfError
            case .progress: return .rfOrange
            case .after: return .rfSuccess
            }
        }
        var icon: String {
            switch self {
            case .before: return "clock.arrow.circlepath"
            case .problem: return "exclamationmark.triangle.fill"
            case .progress: return "arrow.triangle.2.circlepath"
            case .after: return "checkmark.circle.fill"
            }
        }
    }
}

// MARK: - Notification Model
struct RFNotification: Identifiable, Codable {
    var id: UUID = UUID()
    var type: NotificationType
    var title: String
    var body: String
    var scheduledDate: Date
    var isEnabled: Bool = true

    enum NotificationType: String, Codable, CaseIterable {
        case deadline = "Deadline"
        case warning = "Warning"
        case weeklyCheck = "Weekly Check"

        var icon: String {
            switch self {
            case .deadline: return "calendar.badge.exclamationmark"
            case .warning: return "exclamationmark.triangle"
            case .weeklyCheck: return "repeat"
            }
        }
        var color: Color {
            switch self {
            case .deadline: return .rfError
            case .warning: return .rfWarning
            case .weeklyCheck: return .rfAccent
            }
        }
    }
}
