import SwiftUI

struct RoomsView: View {
    @EnvironmentObject var roomStore: RoomStore
    @EnvironmentObject var projectStore: ProjectStore
    @State private var showAdd = false
    @State private var selectedProjectId: UUID? = nil

    var rooms: [RFRoom] {
        if let pid = selectedProjectId {
            return roomStore.rooms(for: pid)
        }
        return roomStore.rooms
    }

    var body: some View {
        NavigationView {
            ScrollView {
                VStack(spacing: 16) {
                    // Project filter
                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: 10) {
                            FilterChip(label: "All", isSelected: selectedProjectId == nil) {
                                selectedProjectId = nil
                            }
                            ForEach(projectStore.activeProjects) { project in
                                FilterChip(label: project.name, isSelected: selectedProjectId == project.id) {
                                    selectedProjectId = project.id
                                }
                            }
                        }
                        .padding(.horizontal, 18)
                    }

                    if rooms.isEmpty {
                        VStack(spacing: 16) {
                            Image(systemName: "square.split.2x2")
                                .font(.system(size: 48))
                                .foregroundColor(.rfTextDisabled)
                            Text("No rooms yet")
                                .font(RFFont.headline())
                                .foregroundColor(.rfTextSecondary)
                            Button("Add Room") { showAdd = true }
                                .buttonStyle(RFSmallButtonStyle())
                        }
                        .frame(maxWidth: .infinity)
                        .padding(.top, 60)
                    } else {
                        ForEach(rooms) { room in
                            NavigationLink(destination: RoomDetailView(room: room)) {
                                RoomCard(room: room)
                                    .padding(.horizontal, 18)
                            }
                            .buttonStyle(PlainButtonStyle())
                        }
                    }

                    Button("Add Room") { showAdd = true }
                        .buttonStyle(RFPrimaryButtonStyle())
                        .padding(.horizontal, 18)
                        .padding(.bottom, 24)
                }
                .padding(.top, 8)
            }
            .background(Color.rfBackground.ignoresSafeArea())
            .navigationTitle("Rooms")
            .sheet(isPresented: $showAdd) {
                AddRoomView(projectId: selectedProjectId ?? projectStore.activeProjects.first?.id ?? UUID())
            }
        }
    }
}

struct RoomCard: View {
    let room: RFRoom
    @EnvironmentObject var roomStore: RoomStore

    var body: some View {
        HStack(spacing: 16) {
            ZStack {
                RoundedRectangle(cornerRadius: 10)
                    .fill(Color.rfAccent.opacity(0.1))
                    .frame(width: 52, height: 52)
                Image(systemName: "square.split.2x2.fill")
                    .font(.system(size: 22))
                    .foregroundColor(.rfAccent)
            }

            VStack(alignment: .leading, spacing: 4) {
                Text(room.name)
                    .font(RFFont.headline())
                    .foregroundColor(.rfTextPrimary)
                HStack(spacing: 12) {
                    Label("Floor \(room.floor)", systemImage: "building.2")
                        .font(RFFont.caption())
                        .foregroundColor(.rfTextSecondary)
                    Label("\(String(format: "%.1f", room.area)) m²", systemImage: "ruler")
                        .font(RFFont.caption())
                        .foregroundColor(.rfTextSecondary)
                }
            }

            Spacer()

            Text("\(room.recordCount) records")
                .font(RFFont.caption())
                .foregroundColor(.rfTextDisabled)

            Image(systemName: "chevron.right")
                .font(.system(size: 12, weight: .semibold))
                .foregroundColor(.rfTextDisabled)
        }
        .padding(14)
        .background(Color.rfCard)
        .cornerRadius(14)
        .rfCardShadow()
        .swipeActions(edge: .trailing) {
            Button(role: .destructive) {
                withAnimation { roomStore.deleteRoom(room) }
            } label: { Label("Delete", systemImage: "trash") }
        }
    }
}

// MARK: - Add Room
struct AddRoomView: View {
    let projectId: UUID
    @EnvironmentObject var roomStore: RoomStore
    @Environment(\.presentationMode) var presentationMode
    @State private var name = ""
    @State private var floor = 1
    @State private var area = ""
    @State private var notes = ""
    @State private var showConfirm = false

    var body: some View {
        NavigationView {
            ScrollView {
                VStack(spacing: 20) {
                    RFTextField(label: "Room Name", placeholder: "e.g. Living Room", text: $name)
                    RFStepperField(label: "Floor", value: $floor, range: -2...20)
                    RFNumberField(label: "Area (m²)", placeholder: "e.g. 24.5", text: $area)
                    RFTextArea(label: "Notes", placeholder: "Optional notes...", text: $notes)

                    Button("Save Room") {
                        guard !name.isEmpty else { return }
                        let room = RFRoom(
                            projectId: projectId,
                            name: name,
                            floor: floor,
                            area: Double(area) ?? 0,
                            notes: notes)
                        roomStore.addRoom(room)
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
            .navigationTitle("Add Room")
            .navigationBarItems(leading: Button("Cancel") { presentationMode.wrappedValue.dismiss() })
            .overlay(Group {
                if showConfirm { SaveConfirmToast().transition(.move(edge: .top).combined(with: .opacity)) }
            }, alignment: .top)
        }
    }
}

// MARK: - Room Detail
struct RoomDetailView: View {
    let room: RFRoom
    @EnvironmentObject var roomStore: RoomStore
    @EnvironmentObject var recordStore: RecordStore
    @State private var showAddLayout = false
    @State private var showAddRecord = false

    var layouts: [RFLayout] { roomStore.layouts(for: room.id) }
    var records: [RFRecord] { recordStore.records.filter { $0.roomId == room.id } }

    var body: some View {
        ScrollView {
            VStack(spacing: 20) {
                // Room info
                VStack(alignment: .leading, spacing: 12) {
                    HStack {
                        VStack(alignment: .leading) {
                            Text(room.name)
                                .font(RFFont.title2())
                                .foregroundColor(.rfTextPrimary)
                            Text("Floor \(room.floor) · \(String(format: "%.1f", room.area)) m²")
                                .font(RFFont.subheadline())
                                .foregroundColor(.rfTextSecondary)
                        }
                        Spacer()
                    }
                    if !room.notes.isEmpty {
                        Text(room.notes)
                            .font(RFFont.footnote())
                            .foregroundColor(.rfTextSecondary)
                    }
                }
                .padding(16)
                .background(Color.rfCard)
                .cornerRadius(16)
                .rfCardShadow()
                .padding(.horizontal, 18)

                // Layouts
                VStack(alignment: .leading, spacing: 12) {
                    SectionHeader(title: "Fit Check Layouts", icon: "square.dashed")
                    ForEach(layouts) { layout in
                        NavigationLink(destination: FitCheckDetailView(layout: layout)) {
                            LayoutRowCard(layout: layout)
                        }
                        .buttonStyle(PlainButtonStyle())
                    }
                    Button("New Fit Check") { showAddLayout = true }
                        .buttonStyle(RFSecondaryButtonStyle())
                }
                .padding(.horizontal, 18)

                // Records
                VStack(alignment: .leading, spacing: 12) {
                    SectionHeader(title: "Records", icon: "doc.text")
                    ForEach(records.prefix(5)) { record in
                        NavigationLink(destination: RecordDetailView(record: record)) {
                            RecordRowCard(record: record)
                        }
                        .buttonStyle(PlainButtonStyle())
                    }
                    Button("Add Record") { showAddRecord = true }
                        .buttonStyle(RFSecondaryButtonStyle())
                }
                .padding(.horizontal, 18)
                .padding(.bottom, 24)
            }
            .padding(.top, 16)
        }
        .background(Color.rfBackground.ignoresSafeArea())
        .navigationTitle(room.name)
        .navigationBarTitleDisplayMode(.inline)
        .sheet(isPresented: $showAddLayout) { AddLayoutView(roomId: room.id) }
        .sheet(isPresented: $showAddRecord) { AddRecordView(projectId: nil, roomId: room.id) }
    }
}

struct LayoutRowCard: View {
    let layout: RFLayout

    var result: FitCheckResult { layout.fitCheckResult }

    var body: some View {
        HStack(spacing: 14) {
            ZStack {
                RoundedRectangle(cornerRadius: 8)
                    .fill(result.statusColor.opacity(0.12))
                    .frame(width: 40, height: 40)
                Image(systemName: result.score >= 80 ? "checkmark.circle.fill" : "exclamationmark.triangle.fill")
                    .foregroundColor(result.statusColor)
                    .font(.system(size: 18))
            }
            VStack(alignment: .leading, spacing: 3) {
                Text(layout.name)
                    .font(RFFont.callout(.semibold))
                    .foregroundColor(.rfTextPrimary)
                Text("\(Int(layout.roomWidth))×\(Int(layout.roomHeight)) cm · \(layout.furniture.count) items")
                    .font(RFFont.caption())
                    .foregroundColor(.rfTextSecondary)
            }
            Spacer()
            Text(result.statusLabel)
                .font(RFFont.caption(.semibold))
                .foregroundColor(result.statusColor)
        }
        .padding(12)
        .background(Color.rfCard)
        .cornerRadius(12)
        .rfCardShadow()
    }
}
