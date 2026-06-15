import SwiftUI

struct SplashView: View {
    @Binding var isVisible: Bool

    // Animation state
    @State private var isAnimating = false
    @State private var backgroundShift = false
    @State private var roomScale: CGFloat = 0.3
    @State private var roomOpacity: Double = 0
    @State private var furnitureSlide = false
    @State private var logoScale: CGFloat = 0.5
    @State private var logoOpacity: Double = 0
    @State private var taglineOpacity: Double = 0
    @State private var exitScale: CGFloat = 1.0
    @State private var exitOpacity: Double = 1.0
    @State private var particlePositions: [CGFloat] = Array(repeating: 0, count: 6)
    @State private var particleOpacities: [Double] = Array(repeating: 0, count: 6)

    var body: some View {
        ZStack {
            // LAYER 1: Animated gradient background
            LinearGradient(
                colors: backgroundShift
                    ? [Color(hex: "#1E3A5F"), Color(hex: "#0F1E3C"), Color(hex: "#162844")]
                    : [Color(hex: "#0F1E3C"), Color(hex: "#1A2F55"), Color(hex: "#0A1628")],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            .ignoresSafeArea()
            .animation(.easeInOut(duration: 3).repeatForever(autoreverses: true), value: backgroundShift)

            // Floating grid lines (room blueprint feel)
            GridPatternLayer(isAnimating: isAnimating)

            // LAYER 2: Thematic room illustration
            VStack(spacing: 0) {
                Spacer()
                RoomIllustration(
                    roomScale: roomScale,
                    roomOpacity: roomOpacity,
                    furnitureSlide: furnitureSlide
                )
                Spacer()
                Spacer()
            }

            // Floating measurement particles
            ForEach(0..<6, id: \.self) { i in
                MeasurementParticle(index: i, offset: particlePositions[i], opacity: particleOpacities[i])
            }

            // LAYER 3: Logo + Title
            VStack(spacing: 12) {
                Spacer()
                Spacer()

                // App icon
                ZStack {
                    RoundedRectangle(cornerRadius: 20)
                        .fill(LinearGradient(
                            colors: [Color.rfAccent, Color.rfAccentActive],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        ))
                        .frame(width: 80, height: 80)
                        .shadow(color: Color.rfAccent.opacity(0.5), radius: 20, x: 0, y: 8)

                    Image(systemName: "square.dashed")
                        .font(.system(size: 36, weight: .light))
                        .foregroundColor(.white)
                }
                .scaleEffect(logoScale)
                .opacity(logoOpacity)

                Text("Room Fit")
                    .font(.system(size: 36, weight: .bold, design: .rounded))
                    .foregroundColor(.white)
                    .scaleEffect(logoScale)
                    .opacity(logoOpacity)

                Text("Smart furniture fit check")
                    .font(.system(size: 16, weight: .medium, design: .rounded))
                    .foregroundColor(Color.white.opacity(0.6))
                    .opacity(taglineOpacity)

                Spacer()
                    .frame(height: 80)
            }
        }
        .scaleEffect(exitScale)
        .opacity(exitOpacity)
        .onAppear {
            startAnimations()
        }
        .onDisappear {
            stopAnimations()
        }
    }

    private func startAnimations() {
        isAnimating = true
        backgroundShift = true

        // Phase 1: background (0-0.6s)
        withAnimation(.easeIn(duration: 0.6)) {
            for i in 0..<6 {
                withAnimation(.easeOut(duration: 0.8).delay(Double(i) * 0.15)) {
                    particleOpacities[i] = Double.random(in: 0.3...0.7)
                    particlePositions[i] = CGFloat.random(in: -20...20)
                }
            }
        }

        // Phase 2: room animates (0.6-1.4s)
        withAnimation(.spring(response: 0.6, dampingFraction: 0.7).delay(0.6)) {
            roomScale = 1.0
            roomOpacity = 1.0
        }
        withAnimation(.spring(response: 0.5, dampingFraction: 0.8).delay(1.0)) {
            furnitureSlide = true
        }

        // Phase 3: logo appears (1.4-2.2s)
        withAnimation(.spring(response: 0.5, dampingFraction: 0.7).delay(1.4)) {
            logoScale = 1.0
            logoOpacity = 1.0
        }
        withAnimation(.easeIn(duration: 0.4).delay(1.8)) {
            taglineOpacity = 1.0
        }

        // Phase 4: exit (2.5s)
        DispatchQueue.main.asyncAfter(deadline: .now() + 2.6) {
            guard isAnimating else { return }
            withAnimation(.spring(response: 0.5, dampingFraction: 0.8)) {
                exitScale = 1.15
                exitOpacity = 0
            }
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.4) {
                guard isAnimating else { return }
                isVisible = false
            }
        }
    }

    private func stopAnimations() {
        isAnimating = false
        backgroundShift = false
        roomScale = 0.3
        roomOpacity = 0
        furnitureSlide = false
        logoScale = 0.5
        logoOpacity = 0
        taglineOpacity = 0
        exitScale = 1.0
        exitOpacity = 1.0
        for i in 0..<6 {
            particleOpacities[i] = 0
            particlePositions[i] = 0
        }
    }
}

// MARK: - Room Illustration
struct RoomIllustration: View {
    let roomScale: CGFloat
    let roomOpacity: Double
    let furnitureSlide: Bool

    var body: some View {
        ZStack {
            // Room outline
            RoundedRectangle(cornerRadius: 4)
                .stroke(Color.rfAccentSoft.opacity(0.8), lineWidth: 2)
                .frame(width: 200, height: 160)

            // Door opening
            Rectangle()
                .fill(Color(hex: "#0F1E3C"))
                .frame(width: 36, height: 6)
                .offset(y: 80)

            // Door arc
            Arc(startAngle: .degrees(0), endAngle: .degrees(-90))
                .stroke(Color.rfOrangeSoft.opacity(0.7), lineWidth: 1.5)
                .frame(width: 36, height: 36)
                .offset(x: -18, y: 62)

            // Furniture: sofa
            RoundedRectangle(cornerRadius: 6)
                .fill(Color.rfAccent.opacity(0.8))
                .frame(width: 80, height: 32)
                .offset(x: furnitureSlide ? 0 : -150, y: 20)
                .animation(.spring(response: 0.5, dampingFraction: 0.7), value: furnitureSlide)

            // Furniture: table
            RoundedRectangle(cornerRadius: 4)
                .fill(Color.rfOrange.opacity(0.7))
                .frame(width: 50, height: 40)
                .offset(x: furnitureSlide ? -50 : 150, y: -30)
                .animation(.spring(response: 0.5, dampingFraction: 0.7).delay(0.1), value: furnitureSlide)

            // Furniture: wardrobe
            RoundedRectangle(cornerRadius: 3)
                .fill(Color(hex: "#475569").opacity(0.9))
                .frame(width: 28, height: 55)
                .offset(x: furnitureSlide ? 75 : 150, y: -35)
                .animation(.spring(response: 0.5, dampingFraction: 0.7).delay(0.15), value: furnitureSlide)

            // Walk zone highlight
            if furnitureSlide {
                Rectangle()
                    .fill(Color.rfSuccess.opacity(0.15))
                    .frame(width: 30, height: 100)
                    .offset(x: 20)
                    .transition(.opacity)
            }

            // Warning: overlap indicator
            if furnitureSlide {
                Image(systemName: "exclamationmark.triangle.fill")
                    .font(.system(size: 14))
                    .foregroundColor(.rfWarning)
                    .offset(x: -50, y: -50)
                    .transition(.scale.combined(with: .opacity))
            }
        }
        .scaleEffect(roomScale)
        .opacity(roomOpacity)
    }
}

// MARK: - Grid Pattern
struct GridPatternLayer: View {
    let isAnimating: Bool
    @State private var phase: CGFloat = 0

    var body: some View {
        Canvas { context, size in
            let spacing: CGFloat = 40
            context.stroke(
                gridPath(size: size, spacing: spacing, phase: phase),
                with: .color(Color.rfAccent.opacity(0.08)),
                lineWidth: 0.5
            )
        }
        .ignoresSafeArea()
        .onAppear {
            guard isAnimating else { return }
            withAnimation(.linear(duration: 8).repeatForever(autoreverses: false)) {
                phase = 40
            }
        }
    }

    func gridPath(size: CGSize, spacing: CGFloat, phase: CGFloat) -> Path {
        var path = Path()
        var x: CGFloat = phase.truncatingRemainder(dividingBy: spacing) - spacing
        while x < size.width {
            path.move(to: CGPoint(x: x, y: 0))
            path.addLine(to: CGPoint(x: x, y: size.height))
            x += spacing
        }
        var y: CGFloat = phase.truncatingRemainder(dividingBy: spacing) - spacing
        while y < size.height {
            path.move(to: CGPoint(x: 0, y: y))
            path.addLine(to: CGPoint(x: size.width, y: y))
            y += spacing
        }
        return path
    }
}

// MARK: - Measurement Particle
struct MeasurementParticle: View {
    let index: Int
    let offset: CGFloat
    let opacity: Double

    private let labels = ["220cm", "60cm", "80°", "140cm", "45cm", "✓ OK"]
    private let xPositions: [CGFloat] = [-140, 100, -80, 120, -110, 90]
    private let yPositions: [CGFloat] = [-200, -150, 50, 100, 200, -80]

    var body: some View {
        Text(labels[index])
            .font(.system(size: 11, weight: .medium, design: .monospaced))
            .foregroundColor(Color.rfAccentSoft.opacity(0.7))
            .padding(.horizontal, 8)
            .padding(.vertical, 4)
            .background(Color.rfAccent.opacity(0.1))
            .cornerRadius(6)
            .offset(x: xPositions[index], y: yPositions[index] + offset)
            .opacity(opacity)
    }
}

// MARK: - Arc Shape
struct Arc: Shape {
    var startAngle: Angle
    var endAngle: Angle

    func path(in rect: CGRect) -> Path {
        var path = Path()
        let center = CGPoint(x: rect.maxX, y: rect.minY)
        path.addArc(center: center, radius: rect.width, startAngle: startAngle, endAngle: endAngle, clockwise: true)
        return path
    }
}
