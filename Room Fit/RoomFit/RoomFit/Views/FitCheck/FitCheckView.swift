import SwiftUI

struct FitCheckView: View {
    @EnvironmentObject var roomStore: RoomStore
    @EnvironmentObject var furnitureStore: FurnitureStore
    @State private var roomWidth: Double = 400
    @State private var roomHeight: Double = 500
    @State private var doorWidth: Double = 90
    @State private var doorWall: RFLayout.DoorWall = .bottom
    @State private var doorPosition: Double = 0.5
    @State private var furniture: [RFFurniture] = []
    @State private var selectedFurnitureId: UUID? = nil
    @State private var showAddFurniture = false
    @State private var showSaveLayout = false
    @State private var layoutName = ""
    @State private var saveRoomId: UUID? = nil
    @State private var checkResult: FitCheckResult? = nil
    @State private var showResult = false
    @State private var showFurnitureLibrary = false
    @State private var appeared = false

    // Scale: pixels per cm on canvas
    private let canvasWidth: CGFloat = 320
    private var scale: CGFloat {
        canvasWidth / max(CGFloat(roomWidth), 1)
    }
    private var canvasHeight: CGFloat {
        CGFloat(roomHeight) * scale
    }

    var body: some View {
        NavigationView {
            ScrollView {
                VStack(spacing: 20) {
                    // Canvas
                    VStack(alignment: .leading, spacing: 10) {
                        SectionHeader(title: "Room Layout", icon: "square.dashed")
                        RoomCanvas(
                            roomWidth: roomWidth,
                            roomHeight: roomHeight,
                            doorWidth: doorWidth,
                            doorWall: doorWall,
                            doorPosition: doorPosition,
                            furniture: $furniture,
                            selectedId: $selectedFurnitureId,
                            scale: scale,
                            canvasHeight: canvasHeight
                        )
                        .frame(height: min(canvasHeight + 20, 380))
                        .background(Color.rfCard)
                        .cornerRadius(14)
                        .rfCardShadow()
                    }
                    .padding(.horizontal, 18)
                    .opacity(appeared ? 1 : 0)
                    .animation(.spring(response: 0.4, dampingFraction: 0.7), value: appeared)

                    // Room dimensions
                    VStack(alignment: .leading, spacing: 12) {
                        SectionHeader(title: "Room Dimensions", icon: "ruler")
                        HStack(spacing: 12) {
                            RFSliderField(label: "Width", value: $roomWidth, range: 100...1500, unit: "cm")
                            RFSliderField(label: "Depth", value: $roomHeight, range: 100...1500, unit: "cm")
                        }
                    }
                    .padding(.horizontal, 18)

                    // Door settings
                    VStack(alignment: .leading, spacing: 12) {
                        SectionHeader(title: "Door", icon: "rectangle.portrait.arrowtriangle.2.outward")
                        HStack(spacing: 12) {
                            RFSliderField(label: "Door Width", value: $doorWidth, range: 60...120, unit: "cm")
                            VStack(alignment: .leading, spacing: 6) {
                                Text("Wall").font(RFFont.caption(.semibold)).foregroundColor(.rfTextSecondary)
                                Picker("Wall", selection: $doorWall) {
                                    ForEach(RFLayout.DoorWall.allCases, id: \.self) { wall in
                                        Text(wall.rawValue).tag(wall)
                                    }
                                }
                                .pickerStyle(.segmented)
                            }
                        }
                    }
                    .padding(.horizontal, 18)

                    // Furniture controls
                    VStack(alignment: .leading, spacing: 12) {
                        SectionHeader(title: "Furniture", icon: "sofa")

                        // Furniture list
                        ForEach($furniture) { $item in
                            FurnitureEditRow(furniture: $item, isSelected: selectedFurnitureId == item.id) {
                                selectedFurnitureId = item.id
                            } onDelete: {
                                furniture.removeAll { $0.id == item.id }
                                if selectedFurnitureId == item.id { selectedFurnitureId = nil }
                            } onRotate: {
                                item.rotation = (item.rotation + 90).truncatingRemainder(dividingBy: 360)
                            }
                        }

                        HStack(spacing: 12) {
                            Button("Add from Library") { showFurnitureLibrary = true }
                                .buttonStyle(RFSecondaryButtonStyle())
                            Button("Custom") { showAddFurniture = true }
                                .buttonStyle(RFSmallButtonStyle(color: .rfOrange))
                        }
                    }
                    .padding(.horizontal, 18)

                    // Check Fit button
                    VStack(spacing: 12) {
                        Button("Check Fit") {
                            let layout = buildLayout()
                            withAnimation(.spring(response: 0.4, dampingFraction: 0.7)) {
                                checkResult = layout.fitCheckResult
                                showResult = true
                            }
                        }
                        .buttonStyle(RFPrimaryButtonStyle())

                        if showResult, let result = checkResult {
                            FitResultCard(result: result)
                                .transition(.move(edge: .bottom).combined(with: .opacity))
                        }

                        Button("Save Layout") { showSaveLayout = true }
                            .buttonStyle(RFSecondaryButtonStyle())
                    }
                    .padding(.horizontal, 18)
                    .padding(.bottom, 24)
                }
                .padding(.top, 8)
            }
            .background(Color.rfBackground.ignoresSafeArea())
            .navigationTitle("Fit Check")
            .sheet(isPresented: $showAddFurniture) { AddFurnitureView { f in furniture.append(f) } }
            .sheet(isPresented: $showFurnitureLibrary) {
                FurnitureLibrarySheet { f in
                    var placed = f
                    placed.x = roomWidth / 2
                    placed.y = roomHeight / 2
                    furniture.append(placed)
                }
            }
            .sheet(isPresented: $showSaveLayout) {
                SaveLayoutSheet(
                    layoutName: $layoutName,
                    roomId: $saveRoomId,
                    layout: buildLayout()
                )
            }
        }
        .onAppear {
            withAnimation(.spring(response: 0.4, dampingFraction: 0.7)) { appeared = true }
        }
    }

    private func buildLayout() -> RFLayout {
        let doorX = doorWall == .left || doorWall == .right
            ? roomHeight * doorPosition
            : roomWidth * doorPosition
        let doorY = doorX
        return RFLayout(
            id: UUID(),
            roomId: UUID(),
            name: layoutName.isEmpty ? "Layout" : layoutName,
            roomWidth: roomWidth,
            roomHeight: roomHeight,
            doorX: doorX,
            doorY: doorY,
            doorWidth: doorWidth,
            doorWall: doorWall,
            furniture: furniture
        )
    }
}

// MARK: - Room Canvas
struct RoomCanvas: View {
    let roomWidth: Double
    let roomHeight: Double
    let doorWidth: Double
    let doorWall: RFLayout.DoorWall
    let doorPosition: Double
    @Binding var furniture: [RFFurniture]
    @Binding var selectedId: UUID?
    let scale: CGFloat
    let canvasHeight: CGFloat

    var body: some View {
        ZStack(alignment: .topLeading) {
            // Room background
            Rectangle()
                .fill(Color.rfBackgroundSecondary)
                .frame(width: CGFloat(roomWidth) * scale, height: canvasHeight)

            // Room border
            Rectangle()
                .stroke(Color.rfAccentSoft, lineWidth: 2)
                .frame(width: CGFloat(roomWidth) * scale, height: canvasHeight)

            // Door gap
            DoorOnWall(
                roomWidth: roomWidth,
                roomHeight: roomHeight,
                doorWidth: doorWidth,
                doorWall: doorWall,
                doorPosition: doorPosition,
                scale: scale,
                canvasHeight: canvasHeight
            )

            // Walk zone highlight
            WalkZoneOverlay(
                roomWidth: roomWidth,
                roomHeight: roomHeight,
                doorWidth: doorWidth,
                doorWall: doorWall,
                doorPosition: doorPosition,
                scale: scale,
                canvasHeight: canvasHeight
            )

            // Furniture pieces
            ForEach($furniture) { $item in
                FurniturePieceView(
                    furniture: $item,
                    isSelected: selectedId == item.id,
                    scale: scale,
                    roomW: roomWidth,
                    roomH: roomHeight
                ) {
                    selectedId = item.id
                }
            }

            // Dimension labels
            Text("\(Int(roomWidth)) cm")
                .font(.system(size: 10, weight: .medium, design: .monospaced))
                .foregroundColor(.rfTextDisabled)
                .offset(x: CGFloat(roomWidth) * scale / 2 - 20, y: canvasHeight + 4)

            Text("\(Int(roomHeight)) cm")
                .font(.system(size: 10, weight: .medium, design: .monospaced))
                .foregroundColor(.rfTextDisabled)
                .rotationEffect(.degrees(-90))
                .offset(x: -30, y: canvasHeight / 2)
        }
        .padding(16)
        .clipped()
    }
}

// MARK: - Door On Wall
struct DoorOnWall: View {
    let roomWidth, roomHeight, doorWidth: Double
    let doorWall: RFLayout.DoorWall
    let doorPosition: Double
    let scale: CGFloat
    let canvasHeight: CGFloat

    var body: some View {
        let dw = CGFloat(doorWidth) * scale
        let pos = CGFloat(doorPosition)

        Group {
            switch doorWall {
            case .bottom:
                let x = CGFloat(roomWidth) * scale * pos - dw/2
                ZStack(alignment: .topLeading) {
                    Rectangle()
                        .fill(Color.rfBackground)
                        .frame(width: dw, height: 4)
                        .offset(x: x, y: canvasHeight - 2)
                    // Door swing arc
                    Arc(startAngle: .degrees(0), endAngle: .degrees(-90))
                        .stroke(Color.rfOrange.opacity(0.6), lineWidth: 1)
                        .frame(width: dw, height: dw)
                        .offset(x: x, y: canvasHeight - dw)
                }
            case .top:
                let x = CGFloat(roomWidth) * scale * pos - dw/2
                Rectangle()
                    .fill(Color.rfBackground)
                    .frame(width: dw, height: 4)
                    .offset(x: x, y: -2)
            case .left:
                let y = canvasHeight * pos - dw/2
                Rectangle()
                    .fill(Color.rfBackground)
                    .frame(width: 4, height: dw)
                    .offset(x: -2, y: y)
            case .right:
                let y = canvasHeight * pos - dw/2
                Rectangle()
                    .fill(Color.rfBackground)
                    .frame(width: 4, height: dw)
                    .offset(x: CGFloat(roomWidth) * scale - 2, y: y)
            }
        }
    }
}

// MARK: - Walk Zone Overlay
struct WalkZoneOverlay: View {
    let roomWidth, roomHeight, doorWidth: Double
    let doorWall: RFLayout.DoorWall
    let doorPosition: Double
    let scale: CGFloat
    let canvasHeight: CGFloat

    var body: some View {
        let clearance: CGFloat = 80 * scale
        let dw = CGFloat(doorWidth) * scale

        Group {
            switch doorWall {
            case .bottom:
                let x = CGFloat(roomWidth) * scale * CGFloat(doorPosition) - dw/2
                Rectangle()
                    .fill(Color.rfSuccess.opacity(0.12))
                    .frame(width: dw, height: clearance)
                    .offset(x: x, y: canvasHeight - clearance)
            case .top:
                let x = CGFloat(roomWidth) * scale * CGFloat(doorPosition) - dw/2
                Rectangle()
                    .fill(Color.rfSuccess.opacity(0.12))
                    .frame(width: dw, height: clearance)
                    .offset(x: x, y: 0)
            case .left:
                let y = canvasHeight * CGFloat(doorPosition) - dw/2
                Rectangle()
                    .fill(Color.rfSuccess.opacity(0.12))
                    .frame(width: clearance, height: dw)
                    .offset(x: 0, y: y)
            case .right:
                let y = canvasHeight * CGFloat(doorPosition) - dw/2
                Rectangle()
                    .fill(Color.rfSuccess.opacity(0.12))
                    .frame(width: clearance, height: dw)
                    .offset(x: CGFloat(roomWidth) * scale - clearance, y: y)
            }
        }
    }
}

// MARK: - Furniture Piece View
struct FurniturePieceView: View {
    @Binding var furniture: RFFurniture
    let isSelected: Bool
    let scale: CGFloat
    let roomW: Double
    let roomH: Double
    let onTap: () -> Void

    @GestureState private var dragState: CGSize = .zero

    var body: some View {
        let w = CGFloat(furniture.width) * scale
        let h = CGFloat(furniture.depth) * scale
        let x = CGFloat(furniture.x) * scale - w/2 + dragState.width
        let y = CGFloat(furniture.y) * scale - h/2 + dragState.height

        ZStack {
            RoundedRectangle(cornerRadius: 4)
                .fill(Color(hex: furniture.color).opacity(0.75))
                .overlay(
                    RoundedRectangle(cornerRadius: 4)
                        .stroke(isSelected ? Color.white : Color.clear, lineWidth: 2)
                )

            Text(furniture.name)
                .font(.system(size: max(8, min(w/6, 12)), weight: .semibold, design: .rounded))
                .foregroundColor(.white)
                .lineLimit(1)
                .minimumScaleFactor(0.5)
                .padding(2)
        }
        .frame(width: w, height: h)
        .rotationEffect(.degrees(furniture.rotation))
        .scaleEffect(isSelected ? 1.04 : 1.0)
        .offset(x: x, y: y)
        .gesture(
            DragGesture()
                .updating($dragState) { val, state, _ in state = val.translation }
                .onEnded { val in
                    furniture.x = max(furniture.width/2, min(roomW - furniture.width/2,
                        furniture.x + Double(val.translation.width / scale)))
                    furniture.y = max(furniture.depth/2, min(roomH - furniture.depth/2,
                        furniture.y + Double(val.translation.height / scale)))
                }
        )
        .onTapGesture { onTap() }
        .animation(.spring(response: 0.4, dampingFraction: 0.7), value: isSelected)
    }
}

// MARK: - Furniture Edit Row
struct FurnitureEditRow: View {
    @Binding var furniture: RFFurniture
    let isSelected: Bool
    let onTap: () -> Void
    let onDelete: () -> Void
    let onRotate: () -> Void

    var body: some View {
        HStack(spacing: 12) {
            Button(action: onTap) {
                RoundedRectangle(cornerRadius: 6)
                    .fill(Color(hex: furniture.color).opacity(0.8))
                    .frame(width: 32, height: 32)
                    .overlay(
                        Image(systemName: furniture.category.icon)
                            .font(.system(size: 14))
                            .foregroundColor(.white)
                    )
            }

            VStack(alignment: .leading, spacing: 2) {
                Text(furniture.name)
                    .font(RFFont.callout(.semibold))
                    .foregroundColor(.rfTextPrimary)
                Text("\(Int(furniture.width))×\(Int(furniture.depth)) cm · \(Int(furniture.rotation))°")
                    .font(RFFont.caption())
                    .foregroundColor(.rfTextSecondary)
            }

            Spacer()

            HStack(spacing: 8) {
                Button(action: onRotate) {
                    Image(systemName: "rotate.right")
                        .font(.system(size: 14))
                        .foregroundColor(.rfAccent)
                }
                Button(action: onDelete) {
                    Image(systemName: "trash")
                        .font(.system(size: 14))
                        .foregroundColor(.rfError)
                }
            }
        }
        .padding(12)
        .background(isSelected ? Color.rfAccent.opacity(0.08) : Color.rfCard)
        .cornerRadius(12)
        .overlay(RoundedRectangle(cornerRadius: 12).stroke(isSelected ? Color.rfAccent : Color.clear, lineWidth: 1.5))
        .rfCardShadow()
    }
}

// MARK: - Fit Result Card
struct FitResultCard: View {
    let result: FitCheckResult

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack {
                ZStack {
                    Circle()
                        .fill(result.statusColor.opacity(0.15))
                        .frame(width: 48, height: 48)
                    Text("\(result.score)")
                        .font(RFFont.headline())
                        .foregroundColor(result.statusColor)
                }
                VStack(alignment: .leading, spacing: 4) {
                    Text(result.statusLabel)
                        .font(RFFont.headline())
                        .foregroundColor(result.statusColor)
                    Text("Score: \(result.score)/100")
                        .font(RFFont.caption())
                        .foregroundColor(.rfTextSecondary)
                }
                Spacer()
            }

            if result.blockedDoor {
                WarningLine(text: "Door is blocked", isError: true)
            }
            if result.overlapCount > 0 {
                WarningLine(text: "\(result.overlapCount) furniture overlaps", isError: true)
            }
            if result.outOfBoundsCount > 0 {
                WarningLine(text: "\(result.outOfBoundsCount) items out of bounds", isError: true)
            }
            ForEach(result.narrowPassages.prefix(3)) { w in
                WarningLine(text: w.description, isError: w.severity == .error)
            }
        }
        .padding(16)
        .background(result.statusColor.opacity(0.06))
        .cornerRadius(14)
        .overlay(RoundedRectangle(cornerRadius: 14).stroke(result.statusColor.opacity(0.2), lineWidth: 1))
    }
}

struct WarningLine: View {
    let text: String
    let isError: Bool

    var body: some View {
        HStack(spacing: 8) {
            Image(systemName: isError ? "xmark.circle.fill" : "exclamationmark.triangle.fill")
                .foregroundColor(isError ? .rfError : .rfWarning)
                .font(.system(size: 13))
            Text(text)
                .font(RFFont.footnote())
                .foregroundColor(.rfTextSecondary)
        }
    }
}

// MARK: - Fit Check Detail
struct FitCheckDetailView: View {
    @State var layout: RFLayout
    @EnvironmentObject var roomStore: RoomStore

    var result: FitCheckResult { layout.fitCheckResult }

    var body: some View {
        ScrollView {
            VStack(spacing: 20) {
                FitResultCard(result: result)
                    .padding(.horizontal, 18)

                VStack(alignment: .leading, spacing: 8) {
                    SectionHeader(title: "Layout Details", icon: "info.circle")
                    HStack {
                        InfoRow(label: "Room", value: "\(Int(layout.roomWidth))×\(Int(layout.roomHeight)) cm")
                        InfoRow(label: "Door", value: "\(Int(layout.doorWidth)) cm")
                        InfoRow(label: "Wall", value: layout.doorWall.rawValue)
                        InfoRow(label: "Items", value: "\(layout.furniture.count)")
                    }
                }
                .padding(.horizontal, 18)

                VStack(alignment: .leading, spacing: 12) {
                    SectionHeader(title: "Furniture", icon: "sofa")
                    ForEach(layout.furniture) { item in
                        HStack {
                            RoundedRectangle(cornerRadius: 4)
                                .fill(Color(hex: item.color))
                                .frame(width: 8, height: 32)
                            Text(item.name)
                                .font(RFFont.callout())
                                .foregroundColor(.rfTextPrimary)
                            Spacer()
                            Text("\(Int(item.width))×\(Int(item.depth)) cm")
                                .font(RFFont.caption())
                                .foregroundColor(.rfTextSecondary)
                        }
                        .padding(10)
                        .background(Color.rfCard)
                        .cornerRadius(10)
                    }
                }
                .padding(.horizontal, 18)
                .padding(.bottom, 24)
            }
            .padding(.top, 16)
        }
        .background(Color.rfBackground.ignoresSafeArea())
        .navigationTitle(layout.name)
        .navigationBarTitleDisplayMode(.inline)
    }
}

struct InfoRow: View {
    let label: String
    let value: String

    var body: some View {
        VStack(spacing: 4) {
            Text(value)
                .font(RFFont.callout(.semibold))
                .foregroundColor(.rfTextPrimary)
            Text(label)
                .font(RFFont.caption())
                .foregroundColor(.rfTextSecondary)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 10)
        .background(Color.rfCard)
        .cornerRadius(10)
    }
}

// MARK: - Furniture Library Sheet
struct FurnitureLibrarySheet: View {
    @EnvironmentObject var furnitureStore: FurnitureStore
    @Environment(\.presentationMode) var presentationMode
    let onSelect: (RFFurniture) -> Void

    @State private var selectedCategory: RFFurniture.FurnitureCategory? = nil

    var filtered: [RFFurniture] {
        if let cat = selectedCategory { return furnitureStore.library.filter { $0.category == cat } }
        return furnitureStore.library
    }

    var body: some View {
        NavigationView {
            ScrollView {
                VStack(spacing: 16) {
                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: 8) {
                            FilterChip(label: "All", isSelected: selectedCategory == nil) { selectedCategory = nil }
                            ForEach(RFFurniture.FurnitureCategory.allCases, id: \.self) { cat in
                                FilterChip(label: cat.rawValue, isSelected: selectedCategory == cat) {
                                    selectedCategory = cat
                                }
                            }
                        }
                        .padding(.horizontal, 18)
                    }

                    ForEach(filtered) { item in
                        Button {
                            onSelect(item)
                            presentationMode.wrappedValue.dismiss()
                        } label: {
                            HStack(spacing: 14) {
                                ZStack {
                                    RoundedRectangle(cornerRadius: 8)
                                        .fill(Color(hex: item.color).opacity(0.15))
                                        .frame(width: 44, height: 44)
                                    Image(systemName: item.category.icon)
                                        .foregroundColor(Color(hex: item.color))
                                        .font(.system(size: 18))
                                }
                                VStack(alignment: .leading) {
                                    Text(item.name)
                                        .font(RFFont.callout(.semibold))
                                        .foregroundColor(.rfTextPrimary)
                                    Text("\(Int(item.width))×\(Int(item.depth)) cm")
                                        .font(RFFont.caption())
                                        .foregroundColor(.rfTextSecondary)
                                }
                                Spacer()
                                Image(systemName: "plus.circle.fill")
                                    .foregroundColor(.rfAccent)
                                    .font(.system(size: 22))
                            }
                            .padding(14)
                            .background(Color.rfCard)
                            .cornerRadius(12)
                        }
                        .padding(.horizontal, 18)
                    }
                }
                .padding(.top, 8).padding(.bottom, 24)
            }
            .background(Color.rfBackground.ignoresSafeArea())
            .navigationTitle("Furniture Library")
            .navigationBarItems(trailing: Button("Done") { presentationMode.wrappedValue.dismiss() })
        }
    }
}

// MARK: - Add Furniture
struct AddFurnitureView: View {
    @Environment(\.presentationMode) var presentationMode
    @EnvironmentObject var furnitureStore: FurnitureStore
    let onAdd: (RFFurniture) -> Void

    @State private var name = ""
    @State private var width = "100"
    @State private var height = "80"
    @State private var depth = "80"
    @State private var category: RFFurniture.FurnitureCategory = .sofa
    @State private var saveToLibrary = false

    var body: some View {
        NavigationView {
            ScrollView {
                VStack(spacing: 20) {
                    RFTextField(label: "Name", placeholder: "e.g. Corner Sofa", text: $name)
                    RFNumberField(label: "Width (cm)", placeholder: "100", text: $width)
                    RFNumberField(label: "Height (cm)", placeholder: "80", text: $height)
                    RFNumberField(label: "Depth (cm)", placeholder: "80", text: $depth)
                    RFPickerField(label: "Category", options: RFFurniture.FurnitureCategory.allCases.map { $0.rawValue }, selected: Binding(get: { category.rawValue }, set: { v in category = RFFurniture.FurnitureCategory.allCases.first { $0.rawValue == v } ?? .other }))
                    Toggle("Save to library", isOn: $saveToLibrary)
                        .toggleStyle(SwitchToggleStyle(tint: .rfAccent))
                        .font(RFFont.callout())
                        .foregroundColor(.rfTextPrimary)

                    Button("Add Furniture") {
                        guard !name.isEmpty else { return }
                        let f = RFFurniture(
                            name: name,
                            width: Double(width) ?? 100,
                            height: Double(height) ?? 80,
                            depth: Double(depth) ?? 80,
                            x: 0, y: 0, category: category)
                        if saveToLibrary { furnitureStore.add(f) }
                        onAdd(f)
                        presentationMode.wrappedValue.dismiss()
                    }
                    .buttonStyle(RFPrimaryButtonStyle())
                    .disabled(name.isEmpty)
                    .opacity(name.isEmpty ? 0.5 : 1)
                    .padding(.bottom, 24)
                }
                .padding(18)
            }
            .background(Color.rfBackground.ignoresSafeArea())
            .navigationTitle("Custom Furniture")
            .navigationBarItems(leading: Button("Cancel") { presentationMode.wrappedValue.dismiss() })
        }
    }
}

// MARK: - Add Layout Sheet
struct AddLayoutView: View {
    let roomId: UUID
    @EnvironmentObject var roomStore: RoomStore
    @Environment(\.presentationMode) var presentationMode
    @State private var name = ""

    var body: some View {
        NavigationView {
            VStack(spacing: 20) {
                RFTextField(label: "Layout Name", placeholder: "e.g. Option A", text: $name)
                    .padding(.horizontal, 18)
                    .padding(.top, 24)
                Button("Create Layout") {
                    guard !name.isEmpty else { return }
                    let layout = RFLayout(id: UUID(), roomId: roomId, name: name,
                                        roomWidth: 400, roomHeight: 500,
                                        doorX: 200, doorY: 490, doorWidth: 90, furniture: [])
                    roomStore.addLayout(layout)
                    presentationMode.wrappedValue.dismiss()
                }
                .buttonStyle(RFPrimaryButtonStyle())
                .padding(.horizontal, 18)
                .disabled(name.isEmpty)
                .opacity(name.isEmpty ? 0.5 : 1)
                Spacer()
            }
            .background(Color.rfBackground.ignoresSafeArea())
            .navigationTitle("New Layout")
            .navigationBarItems(leading: Button("Cancel") { presentationMode.wrappedValue.dismiss() })
        }
    }
}

// MARK: - Save Layout Sheet
struct SaveLayoutSheet: View {
    @Binding var layoutName: String
    @Binding var roomId: UUID?
    let layout: RFLayout
    @EnvironmentObject var roomStore: RoomStore
    @Environment(\.presentationMode) var presentationMode
    @State private var showConfirm = false

    var body: some View {
        NavigationView {
            VStack(spacing: 20) {
                RFTextField(label: "Layout Name", placeholder: "e.g. Option A", text: $layoutName)
                    .padding(.horizontal, 18)
                    .padding(.top, 24)

                if !roomStore.rooms.isEmpty {
                    VStack(alignment: .leading, spacing: 6) {
                        Text("Save to Room")
                            .font(RFFont.caption(.semibold))
                            .foregroundColor(.rfTextSecondary)
                            .padding(.horizontal, 18)
                        ScrollView(.horizontal, showsIndicators: false) {
                            HStack(spacing: 10) {
                                ForEach(roomStore.rooms) { room in
                                    FilterChip(label: room.name, isSelected: roomId == room.id) {
                                        roomId = room.id
                                    }
                                }
                            }
                            .padding(.horizontal, 18)
                        }
                    }
                }

                Button("Save Layout") {
                    guard !layoutName.isEmpty else { return }
                    var saved = layout
                    saved.name = layoutName
                    saved.roomId = roomId ?? UUID()
                    roomStore.addLayout(saved)
                    showConfirm = true
                    DispatchQueue.main.asyncAfter(deadline: .now() + 0.8) {
                        presentationMode.wrappedValue.dismiss()
                    }
                }
                .buttonStyle(RFPrimaryButtonStyle())
                .padding(.horizontal, 18)
                .disabled(layoutName.isEmpty)
                .opacity(layoutName.isEmpty ? 0.5 : 1)

                Spacer()
            }
            .background(Color.rfBackground.ignoresSafeArea())
            .navigationTitle("Save Layout")
            .navigationBarItems(leading: Button("Cancel") { presentationMode.wrappedValue.dismiss() })
            .overlay(Group {
                if showConfirm { SaveConfirmToast().transition(.move(edge: .top).combined(with: .opacity)) }
            }, alignment: .top)
        }
    }
}
