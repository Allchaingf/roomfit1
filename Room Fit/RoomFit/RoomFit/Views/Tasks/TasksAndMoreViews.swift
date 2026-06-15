import SwiftUI

// MARK: - Tasks View
struct TasksView: View {
    @EnvironmentObject var taskStore: TaskStore
    @EnvironmentObject var projectStore: ProjectStore
    @State private var filter: TaskFilter = .all
    @State private var showAdd = false

    enum TaskFilter: String, CaseIterable { case all = "All", today = "Today", overdue = "Overdue", done = "Done" }

    var filtered: [RFTask] {
        switch filter {
        case .all: return taskStore.tasks.filter { !$0.isDone }
        case .today: return taskStore.todayTasks
        case .overdue: return taskStore.overdueTasks
        case .done: return taskStore.tasks.filter { $0.isDone }
        }
    }

    var body: some View {
        NavigationView {
            VStack(spacing: 0) {
                // Filter tabs
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 8) {
                        ForEach(TaskFilter.allCases, id: \.self) { f in
                            FilterChip(label: f.rawValue, isSelected: filter == f) { filter = f }
                        }
                    }
                    .padding(.horizontal, 18)
                    .padding(.vertical, 12)
                }

                ScrollView {
                    VStack(spacing: 12) {
                        if filtered.isEmpty {
                            VStack(spacing: 16) {
                                Image(systemName: "checklist").font(.system(size: 48)).foregroundColor(.rfTextDisabled)
                                Text("No \(filter.rawValue.lowercased()) tasks").font(RFFont.headline()).foregroundColor(.rfTextSecondary)
                            }.frame(maxWidth: .infinity).padding(.top, 60)
                        } else {
                            ForEach(filtered) { task in
                                TaskCard(task: task)
                                    .padding(.horizontal, 18)
                            }
                        }
                        Button("Add Task") { showAdd = true }
                            .buttonStyle(RFPrimaryButtonStyle())
                            .padding(.horizontal, 18)
                            .padding(.bottom, 24)
                    }
                    .padding(.top, 8)
                }
            }
            .background(Color.rfBackground.ignoresSafeArea())
            .navigationTitle("Tasks")
            .sheet(isPresented: $showAdd) { AddTaskView() }
        }
    }
}

struct TaskCard: View {
    let task: RFTask
    @EnvironmentObject var taskStore: TaskStore
    @State private var showDetail = false

    var body: some View {
        HStack(spacing: 14) {
            Button { taskStore.toggleDone(task) } label: {
                Image(systemName: task.isDone ? "checkmark.circle.fill" : "circle")
                    .font(.system(size: 24))
                    .foregroundColor(task.isDone ? .rfSuccess : .rfTextDisabled)
            }
            VStack(alignment: .leading, spacing: 4) {
                Text(task.title)
                    .font(RFFont.callout(.semibold))
                    .foregroundColor(task.isDone ? .rfTextDisabled : .rfTextPrimary)
                    .strikethrough(task.isDone)
                HStack(spacing: 8) {
                    if let due = task.dueDate {
                        Text(due, style: .date)
                            .font(RFFont.caption())
                            .foregroundColor(task.isOverdue ? .rfError : .rfTextSecondary)
                    }
                    Text(task.priority.rawValue)
                        .font(RFFont.caption(.semibold))
                        .foregroundColor(task.priority.color)
                }
            }
            Spacer()
            Button { showDetail = true } label: {
                Image(systemName: "chevron.right")
                    .font(.system(size: 12, weight: .semibold))
                    .foregroundColor(.rfTextDisabled)
            }
        }
        .padding(14)
        .background(Color.rfCard)
        .cornerRadius(14)
        .rfCardShadow()
        .contextMenu {
            Button(role: .destructive) { taskStore.delete(task) } label: { Label("Delete", systemImage: "trash") }
        }
        .sheet(isPresented: $showDetail) { TaskDetailView(task: task) }
    }
}

struct TaskDetailView: View {
    let task: RFTask
    @EnvironmentObject var taskStore: TaskStore
    @Environment(\.presentationMode) var presentationMode
    @State private var editTitle: String
    @State private var editDue: Date
    @State private var editPriority: RFTask.Priority
    @State private var editNotes: String

    init(task: RFTask) {
        self.task = task
        _editTitle = State(initialValue: task.title)
        _editDue = State(initialValue: task.dueDate ?? Date())
        _editPriority = State(initialValue: task.priority)
        _editNotes = State(initialValue: task.notes)
    }

    var body: some View {
        NavigationView {
            ScrollView {
                VStack(spacing: 20) {
                    RFTextField(label: "Title", placeholder: "Task title", text: $editTitle)
                    RFDateField(label: "Due Date", date: $editDue)
                    RFPickerField(label: "Priority", options: RFTask.Priority.allCases.map { $0.rawValue },
                                 selected: Binding(get: { editPriority.rawValue },
                                                  set: { v in editPriority = RFTask.Priority.allCases.first { $0.rawValue == v } ?? .medium }))
                    RFTextArea(label: "Notes", placeholder: "Optional notes", text: $editNotes)

                    Button("Save Changes") {
                        var updated = task
                        updated.title = editTitle
                        updated.dueDate = editDue
                        updated.priority = editPriority
                        updated.notes = editNotes
                        taskStore.update(updated)
                        presentationMode.wrappedValue.dismiss()
                    }
                    .buttonStyle(RFPrimaryButtonStyle())

                    Button("Mark as \(task.isDone ? "Open" : "Done")") {
                        taskStore.toggleDone(task)
                        presentationMode.wrappedValue.dismiss()
                    }
                    .buttonStyle(RFSecondaryButtonStyle())
                    .padding(.bottom, 24)
                }
                .padding(18)
            }
            .background(Color.rfBackground.ignoresSafeArea())
            .navigationTitle("Task")
            .navigationBarItems(leading: Button("Cancel") { presentationMode.wrappedValue.dismiss() })
        }
    }
}

// MARK: - Add Task
struct AddTaskView: View {
    @EnvironmentObject var taskStore: TaskStore
    @EnvironmentObject var projectStore: ProjectStore
    @Environment(\.presentationMode) var presentationMode
    @State private var title = ""
    @State private var dueDate = Date()
    @State private var hasDue = false
    @State private var priority: RFTask.Priority = .medium
    @State private var notes = ""
    @State private var selectedProject: UUID? = nil
    @State private var showConfirm = false

    var body: some View {
        NavigationView {
            ScrollView {
                VStack(spacing: 20) {
                    RFTextField(label: "Title", placeholder: "Task description", text: $title)
                    Toggle("Set due date", isOn: $hasDue)
                        .toggleStyle(SwitchToggleStyle(tint: .rfAccent))
                        .font(RFFont.callout())
                        .foregroundColor(.rfTextPrimary)
                    if hasDue { RFDateField(label: "Due Date", date: $dueDate) }
                    RFPickerField(label: "Priority", options: RFTask.Priority.allCases.map { $0.rawValue },
                                 selected: Binding(get: { priority.rawValue },
                                                  set: { v in priority = RFTask.Priority.allCases.first { $0.rawValue == v } ?? .medium }))
                    RFTextArea(label: "Notes", placeholder: "Optional", text: $notes)

                    Button("Save") {
                        guard !title.isEmpty else { return }
                        let task = RFTask(title: title, projectId: selectedProject,
                                         dueDate: hasDue ? dueDate : nil,
                                         priority: priority, notes: notes)
                        taskStore.add(task)
                        showConfirm = true
                        DispatchQueue.main.asyncAfter(deadline: .now() + 0.8) {
                            presentationMode.wrappedValue.dismiss()
                        }
                    }
                    .buttonStyle(RFPrimaryButtonStyle())
                    .disabled(title.isEmpty).opacity(title.isEmpty ? 0.5 : 1)
                    .padding(.bottom, 24)
                }
                .padding(18)
            }
            .background(Color.rfBackground.ignoresSafeArea())
            .navigationTitle("New Task")
            .navigationBarItems(leading: Button("Cancel") { presentationMode.wrappedValue.dismiss() })
            .overlay(Group {
                if showConfirm { SaveConfirmToast().transition(.move(edge: .top).combined(with: .opacity)) }
            }, alignment: .top)
        }
    }
}

// MARK: - Records
struct RecordRowCard: View {
    let record: RFRecord

    var body: some View {
        HStack(spacing: 12) {
            ZStack {
                RoundedRectangle(cornerRadius: 8)
                    .fill(Color(hex: record.category.color).opacity(0.12))
                    .frame(width: 36, height: 36)
                Image(systemName: record.category.icon)
                    .font(.system(size: 14))
                    .foregroundColor(Color(hex: record.category.color))
            }
            VStack(alignment: .leading, spacing: 3) {
                Text(record.title)
                    .font(RFFont.callout(.semibold))
                    .foregroundColor(.rfTextPrimary)
                Text("\(record.category.rawValue) · \(record.date, style: .date)")
                    .font(RFFont.caption())
                    .foregroundColor(.rfTextSecondary)
            }
            Spacer()
            StatusBadge(label: record.status.rawValue, color: record.status.color)
        }
        .padding(12)
        .background(Color.rfCard)
        .cornerRadius(12)
        .rfCardShadow()
    }
}

// MARK: - Add Record
struct AddRecordView: View {
    let projectId: UUID?
    let roomId: UUID?
    @EnvironmentObject var recordStore: RecordStore
    @EnvironmentObject var projectStore: ProjectStore
    @Environment(\.presentationMode) var presentationMode
    @State private var title = ""
    @State private var category: RFRecord.RecordCategory = .measurement
    @State private var value = ""
    @State private var comment = ""
    @State private var date = Date()
    @State private var showConfirm = false

    var body: some View {
        NavigationView {
            ScrollView {
                VStack(spacing: 20) {
                    RFTextField(label: "Title", placeholder: "Record title", text: $title)
                    RFDateField(label: "Date", date: $date)
                    RFPickerField(label: "Category", options: RFRecord.RecordCategory.allCases.map { $0.rawValue },
                                 selected: Binding(get: { category.rawValue },
                                                  set: { v in category = RFRecord.RecordCategory.allCases.first { $0.rawValue == v } ?? .note }))
                    RFTextField(label: "Value", placeholder: "e.g. 220cm, €450, Found gap", text: $value)
                    RFTextArea(label: "Comment", placeholder: "Additional details", text: $comment)

                    HStack(spacing: 12) {
                        Button("Save") {
                            guard !title.isEmpty else { return }
                            let record = RFRecord(
                                title: title, roomId: roomId,
                                projectId: projectId ?? projectStore.activeProjects.first?.id ?? UUID(),
                                date: date, category: category, value: value, comment: comment)
                            recordStore.add(record)
                            showConfirm = true
                            DispatchQueue.main.asyncAfter(deadline: .now() + 0.8) {
                                presentationMode.wrappedValue.dismiss()
                            }
                        }
                        .buttonStyle(RFPrimaryButtonStyle())
                        .disabled(title.isEmpty).opacity(title.isEmpty ? 0.5 : 1)

                        Button("Add Another") {
                            guard !title.isEmpty else { return }
                            let record = RFRecord(
                                title: title, roomId: roomId,
                                projectId: projectId ?? projectStore.activeProjects.first?.id ?? UUID(),
                                date: date, category: category, value: value, comment: comment)
                            recordStore.add(record)
                            title = ""; value = ""; comment = ""
                        }
                        .buttonStyle(RFSecondaryButtonStyle())
                        .disabled(title.isEmpty).opacity(title.isEmpty ? 0.5 : 1)
                    }
                    .padding(.bottom, 24)
                }
                .padding(18)
            }
            .background(Color.rfBackground.ignoresSafeArea())
            .navigationTitle("Add Record")
            .navigationBarItems(leading: Button("Cancel") { presentationMode.wrappedValue.dismiss() })
            .overlay(Group {
                if showConfirm { SaveConfirmToast().transition(.move(edge: .top).combined(with: .opacity)) }
            }, alignment: .top)
        }
    }
}

// MARK: - Record Detail
struct RecordDetailView: View {
    let record: RFRecord
    @EnvironmentObject var recordStore: RecordStore
    @EnvironmentObject var taskStore: TaskStore
    @Environment(\.presentationMode) var presentationMode
    @State private var showEdit = false
    @State private var addedTask = false

    var body: some View {
        ScrollView {
            VStack(spacing: 20) {
                VStack(alignment: .leading, spacing: 14) {
                    HStack {
                        Image(systemName: record.category.icon)
                            .font(.system(size: 20))
                            .foregroundColor(Color(hex: record.category.color))
                        Text(record.title)
                            .font(RFFont.title3())
                            .foregroundColor(.rfTextPrimary)
                        Spacer()
                        StatusBadge(label: record.status.rawValue, color: record.status.color)
                    }
                    Divider()
                    InfoRow(label: "Category", value: record.category.rawValue)
                    InfoRow(label: "Date", value: record.date.formatted(date: .abbreviated, time: .omitted))
                    if !record.value.isEmpty { InfoRow(label: "Value", value: record.value) }
                    if !record.comment.isEmpty {
                        Text(record.comment)
                            .font(RFFont.callout())
                            .foregroundColor(.rfTextSecondary)
                    }
                }
                .padding(16)
                .background(Color.rfCard)
                .cornerRadius(16)
                .rfCardShadow()
                .padding(.horizontal, 18)

                VStack(spacing: 12) {
                    Button("Edit") { showEdit = true }
                        .buttonStyle(RFSecondaryButtonStyle())

                    if addedTask {
                        Button("Task Added ✓") {}
                            .buttonStyle(RFSecondaryButtonStyle())
                            .disabled(true)
                    } else {
                        Button("Create Task") {
                            let task = RFTask(title: "Check: \(record.title)", projectId: record.projectId)
                            taskStore.add(task)
                            withAnimation { addedTask = true }
                        }
                        .buttonStyle(RFPrimaryButtonStyle())
                    }

                    Button("Duplicate") {
                        var copy = record
                        copy = RFRecord(
                            title: record.title + " (copy)", roomId: record.roomId,
                            projectId: record.projectId, date: Date(),
                            category: record.category, value: record.value,
                            comment: record.comment)
                        recordStore.add(copy)
                    }
                    .buttonStyle(RFSecondaryButtonStyle())
                }
                .padding(.horizontal, 18)
                .padding(.bottom, 24)
            }
            .padding(.top, 16)
        }
        .background(Color.rfBackground.ignoresSafeArea())
        .navigationTitle("Record")
        .navigationBarTitleDisplayMode(.inline)
        .sheet(isPresented: $showEdit) { EditRecordView(record: record) }
    }
}

struct EditRecordView: View {
    let record: RFRecord
    @EnvironmentObject var recordStore: RecordStore
    @Environment(\.presentationMode) var presentationMode
    @State private var title: String
    @State private var value: String
    @State private var comment: String
    @State private var status: RFRecord.RecordStatus

    init(record: RFRecord) {
        self.record = record
        _title = State(initialValue: record.title)
        _value = State(initialValue: record.value)
        _comment = State(initialValue: record.comment)
        _status = State(initialValue: record.status)
    }

    var body: some View {
        NavigationView {
            ScrollView {
                VStack(spacing: 20) {
                    RFTextField(label: "Title", placeholder: "Title", text: $title)
                    RFTextField(label: "Value", placeholder: "Value", text: $value)
                    RFTextArea(label: "Comment", placeholder: "Comment", text: $comment)
                    RFPickerField(label: "Status", options: RFRecord.RecordStatus.allCases.map { $0.rawValue },
                                 selected: Binding(get: { status.rawValue },
                                                  set: { v in status = RFRecord.RecordStatus.allCases.first { $0.rawValue == v } ?? .open }))
                    Button("Save Changes") {
                        var updated = record
                        updated.title = title; updated.value = value; updated.comment = comment; updated.status = status
                        recordStore.update(updated)
                        presentationMode.wrappedValue.dismiss()
                    }
                    .buttonStyle(RFPrimaryButtonStyle())
                    .disabled(title.isEmpty).opacity(title.isEmpty ? 0.5 : 1)
                    .padding(.bottom, 24)
                }
                .padding(18)
            }
            .background(Color.rfBackground.ignoresSafeArea())
            .navigationTitle("Edit Record")
            .navigationBarItems(leading: Button("Cancel") { presentationMode.wrappedValue.dismiss() })
        }
    }
}

// MARK: - Reports
struct ReportsView: View {
    @EnvironmentObject var taskStore: TaskStore
    @EnvironmentObject var recordStore: RecordStore
    @EnvironmentObject var projectStore: ProjectStore
    @Environment(\.presentationMode) var presentationMode
    @State private var sharedText = ""
    @State private var showShare = false

    var doneCount: Int { taskStore.tasks.filter { $0.isDone }.count }
    var totalTasks: Int { taskStore.tasks.count }
    var issueCount: Int { recordStore.records.filter { $0.category == .issue }.count }
    var measureCount: Int { recordStore.records.filter { $0.category == .measurement }.count }

    var body: some View {
        NavigationView {
            ScrollView {
                VStack(spacing: 20) {
                    // Summary cards
                    HStack(spacing: 12) {
                        StatCard(title: "Done", value: "\(doneCount)/\(totalTasks)", icon: "checkmark.circle.fill", color: .rfSuccess)
                        StatCard(title: "Issues", value: "\(issueCount)", icon: "exclamationmark.triangle.fill", color: .rfError)
                        StatCard(title: "Measures", value: "\(measureCount)", icon: "ruler", color: .rfAccent)
                    }
                    .padding(.horizontal, 18)

                    // Status by category chart
                    VStack(alignment: .leading, spacing: 12) {
                        SectionHeader(title: "Records by Category", icon: "chart.bar.fill")
                        RecordsCategoryChart(records: recordStore.records)
                    }
                    .padding(.horizontal, 18)

                    // Progress over time
                    VStack(alignment: .leading, spacing: 12) {
                        SectionHeader(title: "Task Completion", icon: "chart.line.uptrend.xyaxis")
                        ProgressSummaryCard(done: doneCount, total: max(totalTasks, 1))
                    }
                    .padding(.horizontal, 18)

                    // Recent issues
                    VStack(alignment: .leading, spacing: 12) {
                        SectionHeader(title: "Recent Issues", icon: "exclamationmark.triangle.fill", color: .rfError)
                        let issues = recordStore.records.filter { $0.category == .issue }.prefix(5)
                        if issues.isEmpty {
                            EmptyStateRow(text: "No issues recorded")
                        } else {
                            ForEach(issues) { r in RecordRowCard(record: r) }
                        }
                    }
                    .padding(.horizontal, 18)

                    HStack(spacing: 12) {
                        Button("Export PDF") {
                            sharedText = buildReport()
                            showShare = true
                        }
                        .buttonStyle(RFPrimaryButtonStyle())

                        Button("Share") {
                            sharedText = buildReport()
                            showShare = true
                        }
                        .buttonStyle(RFSecondaryButtonStyle())
                    }
                    .padding(.horizontal, 18)
                    .padding(.bottom, 24)
                }
                .padding(.top, 8)
            }
            .background(Color.rfBackground.ignoresSafeArea())
            .navigationTitle("Reports")
            .navigationBarItems(trailing: Button("Done") { presentationMode.wrappedValue.dismiss() })
            .sheet(isPresented: $showShare) {
                ActivityView(text: sharedText)
            }
        }
    }

    private func buildReport() -> String {
        """
        Room Fit Report
        Generated: \(Date().formatted())

        Projects: \(projectStore.activeProjects.count) active
        Tasks: \(doneCount) done / \(totalTasks) total
        Issues: \(issueCount)
        Measurements: \(measureCount)
        """
    }
}

struct RecordsCategoryChart: View {
    let records: [RFRecord]

    var counts: [(RFRecord.RecordCategory, Int)] {
        RFRecord.RecordCategory.allCases.map { cat in
            (cat, records.filter { $0.category == cat }.count)
        }
    }

    var maxCount: Int { counts.map { $0.1 }.max() ?? 1 }

    var body: some View {
        HStack(alignment: .bottom, spacing: 12) {
            ForEach(counts, id: \.0) { cat, count in
                VStack(spacing: 6) {
                    Text("\(count)")
                        .font(RFFont.caption(.semibold))
                        .foregroundColor(.rfTextSecondary)
                    RoundedRectangle(cornerRadius: 6)
                        .fill(Color(hex: cat.color))
                        .frame(height: max(CGFloat(count) / CGFloat(maxCount) * 80, 4))
                    Text(String(cat.rawValue.prefix(4)))
                        .font(RFFont.caption())
                        .foregroundColor(.rfTextSecondary)
                }
                .frame(maxWidth: .infinity)
            }
        }
        .padding(16)
        .background(Color.rfCard)
        .cornerRadius(14)
        .rfCardShadow()
    }
}

struct ActivityView: UIViewControllerRepresentable {
    let text: String
    func makeUIViewController(context: Context) -> UIActivityViewController {
        UIActivityViewController(activityItems: [text], applicationActivities: nil)
    }
    func updateUIViewController(_ uiViewController: UIActivityViewController, context: Context) {}
}

// MARK: - Photos View
struct PhotosView: View {
    @EnvironmentObject var photoStore: PhotoStore
    @State private var selectedCategory: RFPhoto.PhotoCategory? = nil
    @State private var showAdd = false
    @State private var showImagePicker = false
    @State private var newCaption = ""
    @State private var newCategory: RFPhoto.PhotoCategory = .before

    var filtered: [RFPhoto] {
        if let cat = selectedCategory { return photoStore.photos(for: cat) }
        return photoStore.photos
    }

    var body: some View {
        NavigationView {
            ScrollView {
                VStack(spacing: 16) {
                    // Category filter
                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: 8) {
                            FilterChip(label: "All", isSelected: selectedCategory == nil) { selectedCategory = nil }
                            ForEach(RFPhoto.PhotoCategory.allCases, id: \.self) { cat in
                                FilterChip(label: cat.rawValue, isSelected: selectedCategory == cat) {
                                    selectedCategory = cat
                                }
                            }
                        }
                        .padding(.horizontal, 18)
                    }

                    if filtered.isEmpty {
                        VStack(spacing: 16) {
                            Image(systemName: "photo.on.rectangle").font(.system(size: 48)).foregroundColor(.rfTextDisabled)
                            Text("No photos yet").font(RFFont.headline()).foregroundColor(.rfTextSecondary)
                            Button("Add Photo") { showAdd = true }.buttonStyle(RFSmallButtonStyle())
                        }.frame(maxWidth: .infinity).padding(.top, 60)
                    } else {
                        LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 12) {
                            ForEach(filtered) { photo in
                                PhotoThumb(photo: photo)
                            }
                        }
                        .padding(.horizontal, 18)
                    }

                    Button("Add Photo") { showAdd = true }
                        .buttonStyle(RFPrimaryButtonStyle())
                        .padding(.horizontal, 18)
                        .padding(.bottom, 24)
                }
                .padding(.top, 8)
            }
            .background(Color.rfBackground.ignoresSafeArea())
            .navigationTitle("Photos")
            .sheet(isPresented: $showAdd) { AddPhotoView() }
        }
    }
}

struct PhotoThumb: View {
    let photo: RFPhoto
    @EnvironmentObject var photoStore: PhotoStore

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            if let uiImage = UIImage(data: photo.imageData) {
                Image(uiImage: uiImage)
                    .resizable().scaledToFill()
                    .frame(height: 120).clipped().cornerRadius(10)
            } else {
                RoundedRectangle(cornerRadius: 10)
                    .fill(Color.rfBackgroundDeep)
                    .frame(height: 120)
                    .overlay(Image(systemName: "photo").foregroundColor(.rfTextDisabled))
            }
            HStack {
                Image(systemName: photo.category.icon)
                    .font(.system(size: 10))
                    .foregroundColor(photo.category.color)
                Text(photo.category.rawValue)
                    .font(RFFont.caption(.semibold))
                    .foregroundColor(photo.category.color)
            }
            if !photo.caption.isEmpty {
                Text(photo.caption).font(RFFont.caption()).foregroundColor(.rfTextSecondary).lineLimit(1)
            }
        }
        .contextMenu {
            Button(role: .destructive) { photoStore.delete(photo) } label: { Label("Delete", systemImage: "trash") }
        }
    }
}

struct AddPhotoView: View {
    @EnvironmentObject var photoStore: PhotoStore
    @Environment(\.presentationMode) var presentationMode
    @State private var category: RFPhoto.PhotoCategory = .before
    @State private var caption = ""
    @State private var showImagePicker = false
    @State private var selectedImage: UIImage? = nil

    var body: some View {
        NavigationView {
            ScrollView {
                VStack(spacing: 20) {
                    // Photo picker
                    Button { showImagePicker = true } label: {
                        ZStack {
                            RoundedRectangle(cornerRadius: 14)
                                .fill(Color.rfBackgroundSecondary)
                                .frame(height: 200)
                            if let img = selectedImage {
                                Image(uiImage: img).resizable().scaledToFill().frame(height: 200).cornerRadius(14).clipped()
                            } else {
                                VStack(spacing: 8) {
                                    Image(systemName: "camera.fill").font(.system(size: 32)).foregroundColor(.rfAccent)
                                    Text("Tap to select photo").font(RFFont.callout()).foregroundColor(.rfTextSecondary)
                                }
                            }
                        }
                    }
                    .padding(.horizontal, 18)

                    RFPickerField(label: "Category",
                                 options: RFPhoto.PhotoCategory.allCases.map { $0.rawValue },
                                 selected: Binding(get: { category.rawValue },
                                                  set: { v in category = RFPhoto.PhotoCategory.allCases.first { $0.rawValue == v } ?? .before }))
                        .padding(.horizontal, 18)
                    RFTextField(label: "Caption", placeholder: "Optional description", text: $caption)
                        .padding(.horizontal, 18)

                    Button("Save Photo") {
                        guard let img = selectedImage, let data = img.jpegData(compressionQuality: 0.7) else { return }
                        let photo = RFPhoto(category: category, imageData: data, caption: caption)
                        photoStore.add(photo)
                        presentationMode.wrappedValue.dismiss()
                    }
                    .buttonStyle(RFPrimaryButtonStyle())
                    .padding(.horizontal, 18)
                    .disabled(selectedImage == nil).opacity(selectedImage == nil ? 0.5 : 1)
                    .padding(.bottom, 24)
                }
                .padding(.top, 24)
            }
            .background(Color.rfBackground.ignoresSafeArea())
            .navigationTitle("Add Photo")
            .navigationBarItems(leading: Button("Cancel") { presentationMode.wrappedValue.dismiss() })
            .sheet(isPresented: $showImagePicker) {
                ImagePicker(image: $selectedImage)
            }
        }
    }
}

struct ImagePicker: UIViewControllerRepresentable {
    @Binding var image: UIImage?
    func makeCoordinator() -> Coordinator { Coordinator(self) }
    func makeUIViewController(context: Context) -> UIImagePickerController {
        let picker = UIImagePickerController()
        picker.delegate = context.coordinator
        return picker
    }
    func updateUIViewController(_ vc: UIImagePickerController, context: Context) {}
    class Coordinator: NSObject, UINavigationControllerDelegate, UIImagePickerControllerDelegate {
        let parent: ImagePicker
        init(_ parent: ImagePicker) { self.parent = parent }
        func imagePickerController(_ picker: UIImagePickerController, didFinishPickingMediaWithInfo info: [UIImagePickerController.InfoKey: Any]) {
            parent.image = info[.originalImage] as? UIImage
            picker.dismiss(animated: true)
        }
    }
}
