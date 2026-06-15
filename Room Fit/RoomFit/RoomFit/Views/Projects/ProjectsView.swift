import SwiftUI

struct ProjectsView: View {
    @EnvironmentObject var projectStore: ProjectStore
    @State private var showAdd = false
    @State private var showArchived = false
    @State private var appeared = false

    var body: some View {
        NavigationView {
            ScrollView {
                VStack(spacing: 16) {
                    // Filter toggle
                    HStack {
                        FilterToggle(label: "Active", isSelected: !showArchived) { showArchived = false }
                        FilterToggle(label: "Archived", isSelected: showArchived) { showArchived = true }
                        Spacer()
                        Text("\(showArchived ? projectStore.archivedProjects.count : projectStore.activeProjects.count) projects")
                            .font(RFFont.caption())
                            .foregroundColor(.rfTextDisabled)
                    }
                    .padding(.horizontal, 18)

                    let list = showArchived ? projectStore.archivedProjects : projectStore.activeProjects

                    if list.isEmpty {
                        VStack(spacing: 16) {
                            Image(systemName: "folder")
                                .font(.system(size: 48))
                                .foregroundColor(.rfTextDisabled)
                            Text(showArchived ? "No archived projects" : "No active projects")
                                .font(RFFont.headline())
                                .foregroundColor(.rfTextSecondary)
                            if !showArchived {
                                Button("Create Project") { showAdd = true }
                                    .buttonStyle(RFSmallButtonStyle())
                            }
                        }
                        .frame(maxWidth: .infinity)
                        .padding(.top, 60)
                    } else {
                        ForEach(list) { project in
                            NavigationLink(destination: ProjectDetailView(project: project)) {
                                ProjectCard(project: project)
                                    .padding(.horizontal, 18)
                            }
                            .buttonStyle(PlainButtonStyle())
                        }
                    }

                    if !showArchived {
                        Button("Create Project") { showAdd = true }
                            .buttonStyle(RFPrimaryButtonStyle())
                            .padding(.horizontal, 18)
                            .padding(.bottom, 24)
                    }
                }
                .padding(.top, 8)
            }
            .background(Color.rfBackground.ignoresSafeArea())
            .navigationTitle("Projects")
            .sheet(isPresented: $showAdd) { AddProjectView() }
        }
    }
}

struct ProjectCard: View {
    let project: RFProject
    @EnvironmentObject var projectStore: ProjectStore
    @State private var showActionSheet = false

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack {
                VStack(alignment: .leading, spacing: 4) {
                    Text(project.name)
                        .font(RFFont.headline())
                        .foregroundColor(.rfTextPrimary)
                    Text(project.objectType)
                        .font(RFFont.caption())
                        .foregroundColor(.rfTextSecondary)
                }
                Spacer()
                StatusBadge(label: project.statusLabel, color: Color(hex: project.statusColor))
            }

            HStack(spacing: 20) {
                Label(project.address, systemImage: "location.fill")
                    .font(RFFont.footnote())
                    .foregroundColor(.rfTextSecondary)
                Spacer()
                Label(project.updatedAt, style: .date)
                    .font(RFFont.footnote())
                    .foregroundColor(.rfTextDisabled)
            }
        }
        .padding(16)
        .background(Color.rfCard)
        .cornerRadius(16)
        .rfCardShadow()
        .swipeActions(edge: .trailing) {
            Button(role: .destructive) {
                withAnimation { projectStore.delete(project) }
            } label: {
                Label("Delete", systemImage: "trash")
            }
            Button {
                projectStore.archive(project)
            } label: {
                Label(project.isArchived ? "Unarchive" : "Archive", systemImage: "archivebox")
            }
            .tint(.rfOrange)
        }
    }
}

// MARK: - Add Project
struct AddProjectView: View {
    @EnvironmentObject var projectStore: ProjectStore
    @Environment(\.presentationMode) var presentationMode
    @State private var name = ""
    @State private var objectType = "Apartment"
    @State private var address = ""
    @State private var startDate = Date()
    @State private var notes = ""
    @State private var showConfirm = false

    let objectTypes = ["Apartment", "House", "Studio", "Office", "Commercial"]

    var body: some View {
        NavigationView {
            ScrollView {
                VStack(spacing: 20) {
                    RFTextField(label: "Project Name", placeholder: "e.g. Living Room Redesign", text: $name)
                    RFPickerField(label: "Object Type", options: objectTypes, selected: $objectType)
                    RFTextField(label: "Address / Label", placeholder: "e.g. Flat 4B or Master Bedroom", text: $address)
                    RFDateField(label: "Start Date", date: $startDate)
                    RFTextArea(label: "Notes", placeholder: "Any important notes...", text: $notes)

                    Button("Save Project") {
                        guard !name.isEmpty else { return }
                        let project = RFProject(
                            name: name, objectType: objectType,
                            address: address, startDate: startDate, notes: notes)
                        projectStore.add(project)
                        showConfirm = true
                        DispatchQueue.main.asyncAfter(deadline: .now() + 0.8) {
                            presentationMode.wrappedValue.dismiss()
                        }
                    }
                    .buttonStyle(RFPrimaryButtonStyle())
                    .disabled(name.isEmpty)
                    .opacity(name.isEmpty ? 0.5 : 1)
                    .padding(.bottom, 24)
                }
                .padding(18)
            }
            .background(Color.rfBackground.ignoresSafeArea())
            .navigationTitle("New Project")
            .navigationBarItems(leading: Button("Cancel") { presentationMode.wrappedValue.dismiss() })
            .overlay(
                Group {
                    if showConfirm {
                        SaveConfirmToast()
                            .transition(.move(edge: .top).combined(with: .opacity))
                    }
                }, alignment: .top
            )
        }
    }
}

// MARK: - Project Detail
struct ProjectDetailView: View {
    let project: RFProject
    @EnvironmentObject var roomStore: RoomStore
    @EnvironmentObject var taskStore: TaskStore
    @State private var showAddRoom = false

    var rooms: [RFRoom] { roomStore.rooms(for: project.id) }
    var tasks: [RFTask] { taskStore.tasks.filter { $0.projectId == project.id } }

    var body: some View {
        ScrollView {
            VStack(spacing: 20) {
                // Project info card
                VStack(alignment: .leading, spacing: 12) {
                    HStack {
                        Text(project.name)
                            .font(RFFont.title2())
                            .foregroundColor(.rfTextPrimary)
                        Spacer()
                        StatusBadge(label: project.statusLabel, color: Color(hex: project.statusColor))
                    }
                    Label(project.address, systemImage: "location.fill")
                        .font(RFFont.callout())
                        .foregroundColor(.rfTextSecondary)
                    if !project.notes.isEmpty {
                        Text(project.notes)
                            .font(RFFont.footnote())
                            .foregroundColor(.rfTextSecondary)
                    }
                }
                .padding(16)
                .background(Color.rfCard)
                .cornerRadius(16)
                .rfCardShadow()
                .padding(.horizontal, 18)

                // Rooms section
                VStack(alignment: .leading, spacing: 12) {
                    SectionHeader(title: "Rooms", icon: "square.split.2x2")
                    ForEach(rooms) { room in
                        NavigationLink(destination: RoomDetailView(room: room)) {
                            RoomCard(room: room)
                        }
                        .buttonStyle(PlainButtonStyle())
                    }
                    Button("Add Room") { showAddRoom = true }
                        .buttonStyle(RFSecondaryButtonStyle())
                }
                .padding(.horizontal, 18)

                // Tasks
                VStack(alignment: .leading, spacing: 12) {
                    SectionHeader(title: "Tasks", icon: "checklist")
                    if tasks.isEmpty {
                        EmptyStateRow(text: "No tasks for this project")
                    } else {
                        ForEach(tasks.prefix(5)) { task in
                            TaskRowCompact(task: task)
                        }
                    }
                }
                .padding(.horizontal, 18)
                .padding(.bottom, 24)
            }
            .padding(.top, 16)
        }
        .background(Color.rfBackground.ignoresSafeArea())
        .navigationTitle(project.name)
        .navigationBarTitleDisplayMode(.inline)
        .sheet(isPresented: $showAddRoom) { AddRoomView(projectId: project.id) }
    }
}
