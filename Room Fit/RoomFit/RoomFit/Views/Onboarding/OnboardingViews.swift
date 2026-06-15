import SwiftUI

// MARK: - Onboarding Container
struct OnboardingContainerView: View {
    @EnvironmentObject var appState: AppState
    @State private var currentPage = 0

    var body: some View {
        ZStack {
            Color(hex: "#0F172A").ignoresSafeArea()

            TabView(selection: $currentPage) {
                OnboardingScreen1().tag(0)
                OnboardingScreen2().tag(1)
                OnboardingScreen3().tag(2)
            }
            .tabViewStyle(.page(indexDisplayMode: .never))
            .animation(.spring(response: 0.5, dampingFraction: 0.8), value: currentPage)

            // Bottom controls
            VStack {
                Spacer()
                HStack {
                    // Skip
                    Button("Skip") {
                        withAnimation { appState.hasCompletedOnboarding = true }
                    }
                    .font(.system(size: 16, weight: .medium, design: .rounded))
                    .foregroundColor(Color.white.opacity(0.5))

                    Spacer()

                    // Dots
                    HStack(spacing: 8) {
                        ForEach(0..<3) { i in
                            Circle()
                                .fill(i == currentPage ? Color.rfAccent : Color.white.opacity(0.3))
                                .frame(width: i == currentPage ? 20 : 8, height: 8)
                                .animation(.spring(response: 0.4, dampingFraction: 0.7), value: currentPage)
                        }
                    }

                    Spacer()

                    // Next / Get Started
                    Button(currentPage == 2 ? "Start" : "Next") {
                        if currentPage == 2 {
                            withAnimation { appState.hasCompletedOnboarding = true }
                        } else {
                            withAnimation { currentPage += 1 }
                        }
                    }
                    .font(.system(size: 16, weight: .semibold, design: .rounded))
                    .foregroundColor(.rfAccent)
                }
                .padding(.horizontal, 24)
                .padding(.bottom, 48)
            }
        }
    }
}

// MARK: - Screen 1: Tap to trigger particle burst
struct OnboardingScreen1: View {
    @State private var tapped = false
    @State private var particles: [ParticleDot] = []
    @State private var furnitureBounce = false

    struct ParticleDot: Identifiable {
        let id = UUID()
        var offset: CGSize
        var opacity: Double
        var color: Color
    }

    var body: some View {
        ZStack {
            // Background
            LinearGradient(colors: [Color(hex: "#0F172A"), Color(hex: "#1E293B")],
                          startPoint: .top, endPoint: .bottom)
                .ignoresSafeArea()

            VStack(spacing: 32) {
                Spacer().frame(height: 60)

                // Illustration — tap to burst
                ZStack {
                    // Room silhouette
                    RoundedRectangle(cornerRadius: 8)
                        .stroke(Color.rfAccentSoft.opacity(0.4), lineWidth: 2)
                        .frame(width: 220, height: 180)

                    // Furniture trying to fit through door
                    ZStack {
                        RoundedRectangle(cornerRadius: 6)
                            .fill(Color.rfAccent)
                            .frame(width: 90, height: 38)

                        Text("SOFA")
                            .font(.system(size: 10, weight: .bold, design: .rounded))
                            .foregroundColor(.white)
                    }
                    .scaleEffect(furnitureBounce ? 1.05 : 1.0)
                    .animation(.spring(response: 0.3, dampingFraction: 0.5).repeatForever(autoreverses: true), value: furnitureBounce)
                    .offset(y: tapped ? -20 : 30)
                    .animation(.spring(response: 0.4, dampingFraction: 0.7), value: tapped)

                    // Door gap (too narrow)
                    VStack(spacing: 0) {
                        Spacer()
                        HStack {
                            Spacer()
                            Rectangle()
                                .fill(Color(hex: "#0F172A"))
                                .frame(width: 60, height: 8)
                            Spacer()
                        }
                    }

                    // X warning
                    if tapped {
                        Image(systemName: "xmark.circle.fill")
                            .font(.system(size: 32))
                            .foregroundColor(.rfError)
                            .offset(y: -60)
                            .transition(.scale.combined(with: .opacity))
                    }

                    // Particles
                    ForEach(particles) { p in
                        Circle()
                            .fill(p.color)
                            .frame(width: 8, height: 8)
                            .offset(p.offset)
                            .opacity(p.opacity)
                    }

                    // Tap hint
                    if !tapped {
                        Text("TAP TO SEE")
                            .font(.system(size: 11, weight: .bold, design: .rounded))
                            .foregroundColor(Color.rfAccentSoft.opacity(0.7))
                            .offset(y: 70)
                    }
                }
                .frame(height: 240)
                .onTapGesture { triggerBurst() }

                VStack(spacing: 12) {
                    Text("Understand the problem")
                        .font(.system(size: 28, weight: .bold, design: .rounded))
                        .foregroundColor(.white)
                        .multilineTextAlignment(.center)

                    Text("Furniture doesn't fit through the door.\nCheck sizes before you buy.")
                        .font(.system(size: 16, weight: .regular, design: .rounded))
                        .foregroundColor(Color.white.opacity(0.6))
                        .multilineTextAlignment(.center)
                        .lineSpacing(4)
                }
                .padding(.horizontal, 32)

                Spacer()
            }
        }
        .onAppear { furnitureBounce = true }
        .onDisappear {
            furnitureBounce = false
            tapped = false
            particles = []
        }
    }

    private func triggerBurst() {
        withAnimation { tapped = true }
        particles = (0..<12).map { i in
            let angle = Double(i) * (360.0 / 12.0) * .pi / 180
            let dist = CGFloat.random(in: 60...100)
            return ParticleDot(
                offset: CGSize(width: CGFloat(cos(angle)) * dist, height: CGFloat(sin(angle)) * dist),
                opacity: 1.0,
                color: [Color.rfAccent, Color.rfError, Color.rfOrange, Color.rfWarning].randomElement()!
            )
        }
        withAnimation(.easeOut(duration: 1.0).delay(0.3)) {
            for i in particles.indices { particles[i].opacity = 0 }
        }
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.5) {
            withAnimation { tapped = false; particles = [] }
        }
    }
}

// MARK: - Screen 2: Drag gesture
struct OnboardingScreen2: View {
    @State private var dragOffset: CGSize = .zero
    @State private var furnitureItems: [FurniturePiece] = FurniturePiece.samples
    @State private var draggingId: UUID? = nil

    struct FurniturePiece: Identifiable {
        let id = UUID()
        var name: String
        var width: CGFloat
        var height: CGFloat
        var color: Color
        var x: CGFloat
        var y: CGFloat

        static var samples: [FurniturePiece] {
            [
                FurniturePiece(name: "Sofa", width: 80, height: 34, color: .rfAccent, x: 0, y: 20),
                FurniturePiece(name: "Table", width: 50, height: 40, color: .rfOrange, x: -60, y: -40),
                FurniturePiece(name: "Cabinet", width: 30, height: 55, color: Color(hex: "#475569"), x: 70, y: -30)
            ]
        }
    }

    var body: some View {
        ZStack {
            LinearGradient(colors: [Color(hex: "#0F172A"), Color(hex: "#162032")],
                          startPoint: .top, endPoint: .bottom)
                .ignoresSafeArea()

            VStack(spacing: 32) {
                Spacer().frame(height: 60)

                // Room canvas with draggable furniture
                ZStack {
                    RoundedRectangle(cornerRadius: 8)
                        .fill(Color.rfAccent.opacity(0.05))
                        .overlay(
                            RoundedRectangle(cornerRadius: 8)
                                .stroke(Color.rfAccentSoft.opacity(0.3), lineWidth: 2)
                        )
                        .frame(width: 260, height: 200)

                    ForEach(furnitureItems.indices, id: \.self) { i in
                        RoundedRectangle(cornerRadius: 5)
                            .fill(furnitureItems[i].color.opacity(draggingId == furnitureItems[i].id ? 0.9 : 0.7))
                            .frame(width: furnitureItems[i].width, height: furnitureItems[i].height)
                            .overlay(
                                Text(furnitureItems[i].name)
                                    .font(.system(size: 9, weight: .bold, design: .rounded))
                                    .foregroundColor(.white)
                            )
                            .offset(x: furnitureItems[i].x, y: furnitureItems[i].y)
                            .scaleEffect(draggingId == furnitureItems[i].id ? 1.08 : 1.0)
                            .gesture(
                                DragGesture()
                                    .onChanged { val in
                                        draggingId = furnitureItems[i].id
                                        furnitureItems[i].x += val.translation.width * 0.5
                                        furnitureItems[i].y += val.translation.height * 0.5
                                    }
                                    .onEnded { _ in
                                        withAnimation(.spring(response: 0.4, dampingFraction: 0.7)) {
                                            draggingId = nil
                                        }
                                    }
                            )
                            .animation(.spring(response: 0.4, dampingFraction: 0.7), value: draggingId)
                    }

                    Text("DRAG FURNITURE")
                        .font(.system(size: 10, weight: .bold, design: .rounded))
                        .foregroundColor(Color.rfAccentSoft.opacity(0.5))
                        .offset(y: 85)
                }
                .frame(height: 240)

                VStack(spacing: 12) {
                    Text("Track everything")
                        .font(.system(size: 28, weight: .bold, design: .rounded))
                        .foregroundColor(.white)
                        .multilineTextAlignment(.center)

                    Text("Arrange furniture in your room plan.\nSee what fits before buying.")
                        .font(.system(size: 16, weight: .regular, design: .rounded))
                        .foregroundColor(Color.white.opacity(0.6))
                        .multilineTextAlignment(.center)
                        .lineSpacing(4)
                }
                .padding(.horizontal, 32)

                Spacer()
            }
        }
        .onDisappear {
            furnitureItems = FurniturePiece.samples
            draggingId = nil
        }
    }
}

// MARK: - Screen 3: Scroll-driven animation
struct OnboardingScreen3: View {
    @State private var scrollOffset: CGFloat = 0
    @State private var checkItems: [CheckItem] = CheckItem.samples
    @State private var checkedCount = 0

    struct CheckItem: Identifiable {
        let id = UUID()
        var text: String
        var isChecked: Bool = false
        var delay: Double

        static var samples: [CheckItem] {
            [
                CheckItem(text: "Sofa fits through door ✓", isChecked: false, delay: 0),
                CheckItem(text: "Passage ≥ 60cm cleared", isChecked: false, delay: 0.15),
                CheckItem(text: "No furniture overlaps", isChecked: false, delay: 0.3),
                CheckItem(text: "Walk zones are free", isChecked: false, delay: 0.45)
            ]
        }
    }

    var body: some View {
        ZStack {
            LinearGradient(colors: [Color(hex: "#0F172A"), Color(hex: "#0D1B2E")],
                          startPoint: .top, endPoint: .bottom)
                .ignoresSafeArea()

            VStack(spacing: 32) {
                Spacer().frame(height: 60)

                // Checklist animation
                VStack(spacing: 0) {
                    // Score circle
                    ZStack {
                        Circle()
                            .stroke(Color.rfAccent.opacity(0.2), lineWidth: 8)
                            .frame(width: 100, height: 100)

                        Circle()
                            .trim(from: 0, to: min(CGFloat(checkedCount) / 4.0, 1.0))
                            .stroke(Color.rfSuccess, style: StrokeStyle(lineWidth: 8, lineCap: .round))
                            .frame(width: 100, height: 100)
                            .rotationEffect(.degrees(-90))
                            .animation(.spring(response: 0.4, dampingFraction: 0.7), value: checkedCount)

                        VStack(spacing: 2) {
                            Text("\(checkedCount * 25)%")
                                .font(.system(size: 22, weight: .bold, design: .rounded))
                                .foregroundColor(.white)
                            Text("Ready")
                                .font(.system(size: 11, weight: .medium, design: .rounded))
                                .foregroundColor(Color.white.opacity(0.5))
                        }
                    }
                    .padding(.bottom, 24)

                    // Check items
                    VStack(spacing: 12) {
                        ForEach(checkItems.indices, id: \.self) { i in
                            HStack(spacing: 14) {
                                ZStack {
                                    Circle()
                                        .fill(checkItems[i].isChecked ? Color.rfSuccess : Color.white.opacity(0.1))
                                        .frame(width: 28, height: 28)
                                    if checkItems[i].isChecked {
                                        Image(systemName: "checkmark")
                                            .font(.system(size: 12, weight: .bold))
                                            .foregroundColor(.white)
                                    }
                                }
                                .animation(.spring(response: 0.4, dampingFraction: 0.7), value: checkItems[i].isChecked)

                                Text(checkItems[i].text)
                                    .font(.system(size: 15, weight: .medium, design: .rounded))
                                    .foregroundColor(checkItems[i].isChecked ? .white : Color.white.opacity(0.5))
                                    .animation(.easeInOut(duration: 0.3), value: checkItems[i].isChecked)

                                Spacer()
                            }
                            .padding(.horizontal, 24)
                        }
                    }

                    // Run check button
                    Button {
                        runCheck()
                    } label: {
                        Label("Run Check", systemImage: "play.circle.fill")
                            .font(.system(size: 14, weight: .semibold, design: .rounded))
                            .foregroundColor(.rfAccent)
                    }
                    .padding(.top, 16)
                }

                VStack(spacing: 12) {
                    Text("Get better results")
                        .font(.system(size: 28, weight: .bold, design: .rounded))
                        .foregroundColor(.white)
                        .multilineTextAlignment(.center)

                    Text("Use clear checks, reports and reminders.\nKnow before you move.")
                        .font(.system(size: 16, weight: .regular, design: .rounded))
                        .foregroundColor(Color.white.opacity(0.6))
                        .multilineTextAlignment(.center)
                        .lineSpacing(4)
                }
                .padding(.horizontal, 32)

                Spacer()
            }
        }
        .onDisappear {
            for i in checkItems.indices { checkItems[i].isChecked = false }
            checkedCount = 0
        }
    }

    private func runCheck() {
        checkedCount = 0
        for i in checkItems.indices { checkItems[i].isChecked = false }
        for i in checkItems.indices {
            DispatchQueue.main.asyncAfter(deadline: .now() + checkItems[i].delay + 0.2) {
                withAnimation { checkItems[i].isChecked = true; checkedCount += 1 }
            }
        }
    }
}
