import SwiftUI

struct DashboardView: View {
    @EnvironmentObject var projectStore: ProjectStore
    @EnvironmentObject var taskStore: TaskStore
    @EnvironmentObject var recordStore: RecordStore
    @State private var showQuickCheck = false
    @State private var showAddProject = false
    @State private var showReports = false
    @State private var appeared = false

    var body: some View {
        NavigationView {
            ScrollView {
                VStack(spacing: 20) {
                    // Header
                    HStack {
                        VStack(alignment: .leading, spacing: 4) {
                            Text("Room Fit")
                                .font(RFFont.title())
                                .foregroundColor(.rfTextPrimary)
                            Text("Your furniture planning hub")
                                .font(RFFont.subheadline())
                                .foregroundColor(.rfTextSecondary)
                        }
                        Spacer()
                        Image(systemName: "square.dashed")
                            .font(.system(size: 28, weight: .semibold))
                            .foregroundColor(.rfAccent)
                    }
                    .padding(.horizontal, 18)
                    .padding(.top, 8)
                    .opacity(appeared ? 1 : 0)
                    .offset(y: appeared ? 0 : -20)

                    // Active project card
                    if let project = projectStore.activeProjects.first {
                        ActiveProjectCard(project: project)
                            .padding(.horizontal, 18)
                            .opacity(appeared ? 1 : 0)
                            .offset(y: appeared ? 0 : 20)
                            .animation(.spring(response: 0.4, dampingFraction: 0.7).delay(0.1), value: appeared)
                    } else {
                        EmptyProjectCard(showAdd: $showAddProject)
                            .padding(.horizontal, 18)
                    }

                    // Quick stats row
                    HStack(spacing: 12) {
                        StatCard(title: "Projects", value: "\(projectStore.activeProjects.count)", icon: "folder.fill", color: .rfAccent)
                        StatCard(title: "Tasks", value: "\(taskStore.todayTasks.count)", icon: "checklist", color: .rfOrange)
                        StatCard(title: "Overdue", value: "\(taskStore.overdueTasks.count)", icon: "exclamationmark.circle.fill", color: .rfError)
                    }
                    .padding(.horizontal, 18)
                    .opacity(appeared ? 1 : 0)
                    .animation(.spring(response: 0.4, dampingFraction: 0.7).delay(0.15), value: appeared)

                    // Today actions
                    VStack(alignment: .leading, spacing: 12) {
                        SectionHeader(title: "Today's Tasks", icon: "sun.max.fill")
                        if taskStore.todayTasks.isEmpty {
                            EmptyStateRow(text: "No tasks for today")
                        } else {
                            ForEach(taskStore.todayTasks.prefix(3)) { task in
                                TaskRowCompact(task: task)
                            }
                        }
                    }
                    .padding(.horizontal, 18)
                    .opacity(appeared ? 1 : 0)
                    .animation(.spring(response: 0.4, dampingFraction: 0.7).delay(0.2), value: appeared)

                    // Warnings
                    if !taskStore.overdueTasks.isEmpty {
                        VStack(alignment: .leading, spacing: 12) {
                            SectionHeader(title: "Warnings", icon: "exclamationmark.triangle.fill", color: .rfError)
                            ForEach(taskStore.overdueTasks.prefix(2)) { task in
                                WarningRow(task: task)
                            }
                        }
                        .padding(.horizontal, 18)
                    }

                    // Progress
                    VStack(alignment: .leading, spacing: 12) {
                        SectionHeader(title: "Progress", icon: "chart.bar.fill")
                        ProgressSummaryCard(
                            done: taskStore.tasks.filter { $0.isDone }.count,
                            total: max(taskStore.tasks.count, 1)
                        )
                    }
                    .padding(.horizontal, 18)
                    .opacity(appeared ? 1 : 0)
                    .animation(.spring(response: 0.4, dampingFraction: 0.7).delay(0.25), value: appeared)

                    // Action buttons
                    VStack(spacing: 12) {
                        Button("Add Project") { showAddProject = true }
                            .buttonStyle(RFPrimaryButtonStyle())

                        HStack(spacing: 12) {
                            Button("Quick Check") { showQuickCheck = true }
                                .buttonStyle(RFSecondaryButtonStyle())
                            Button("Open Report") { showReports = true }
                                .buttonStyle(RFSecondaryButtonStyle())
                        }
                    }
                    .padding(.horizontal, 18)
                    .padding(.bottom, 24)
                    .opacity(appeared ? 1 : 0)
                    .animation(.spring(response: 0.4, dampingFraction: 0.7).delay(0.3), value: appeared)
                }
            }
            .background(Color.rfBackground.ignoresSafeArea())
            .navigationBarHidden(true)
            .sheet(isPresented: $showAddProject) { AddProjectView() }
            .sheet(isPresented: $showQuickCheck) { FitCheckView() }
            .sheet(isPresented: $showReports) { ReportsView() }
        }
        .onAppear {
            withAnimation(.spring(response: 0.4, dampingFraction: 0.7)) { appeared = true }
        }
    }
}

// MARK: - Supporting components
struct ActiveProjectCard: View {
    let project: RFProject

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack {
                VStack(alignment: .leading, spacing: 4) {
                    Text("Active Project")
                        .font(RFFont.caption(.semibold))
                        .foregroundColor(.rfTextSecondary)
                        .textCase(.uppercase)
                    Text(project.name)
                        .font(RFFont.title3())
                        .foregroundColor(.rfTextPrimary)
                }
                Spacer()
                StatusBadge(label: project.statusLabel, color: Color(hex: project.statusColor))
            }

            HStack(spacing: 16) {
                Label(project.objectType, systemImage: "building.2")
                    .font(RFFont.footnote())
                    .foregroundColor(.rfTextSecondary)
                Label(project.address, systemImage: "location")
                    .font(RFFont.footnote())
                    .foregroundColor(.rfTextSecondary)
            }
        }
        .padding(16)
        .background(Color.rfCard)
        .cornerRadius(16)
        .rfCardShadow()
    }
}

struct EmptyProjectCard: View {
    @Binding var showAdd: Bool

    var body: some View {
        VStack(spacing: 12) {
            Image(systemName: "folder.badge.plus")
                .font(.system(size: 32))
                .foregroundColor(.rfAccentSoft)
            Text("No active projects")
                .font(RFFont.headline())
                .foregroundColor(.rfTextSecondary)
            Button("Create your first project") { showAdd = true }
                .buttonStyle(RFSmallButtonStyle())
        }
        .frame(maxWidth: .infinity)
        .padding(24)
        .background(Color.rfCard)
        .cornerRadius(16)
        .rfCardShadow()
    }
}

struct StatCard: View {
    let title: String
    let value: String
    let icon: String
    let color: Color

    var body: some View {
        VStack(spacing: 8) {
            Image(systemName: icon)
                .font(.system(size: 20))
                .foregroundColor(color)
            Text(value)
                .font(RFFont.title2())
                .foregroundColor(.rfTextPrimary)
            Text(title)
                .font(RFFont.caption())
                .foregroundColor(.rfTextSecondary)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 16)
        .background(Color.rfCard)
        .cornerRadius(14)
        .rfCardShadow()
    }
}

struct SectionHeader: View {
    let title: String
    let icon: String
    var color: Color = .rfAccent

    var body: some View {
        HStack(spacing: 8) {
            Image(systemName: icon)
                .font(.system(size: 14, weight: .semibold))
                .foregroundColor(color)
            Text(title)
                .font(RFFont.headline())
                .foregroundColor(.rfTextPrimary)
            Spacer()
        }
    }
}

struct TaskRowCompact: View {
    @EnvironmentObject var taskStore: TaskStore
    let task: RFTask

    var body: some View {
        HStack(spacing: 12) {
            Button { taskStore.toggleDone(task) } label: {
                Image(systemName: task.isDone ? "checkmark.circle.fill" : "circle")
                    .font(.system(size: 20))
                    .foregroundColor(task.isDone ? .rfSuccess : .rfTextDisabled)
            }
            Text(task.title)
                .font(RFFont.callout())
                .foregroundColor(task.isDone ? .rfTextDisabled : .rfTextPrimary)
                .strikethrough(task.isDone)
            Spacer()
            Circle()
                .fill(task.priority.color)
                .frame(width: 8, height: 8)
        }
        .padding(.horizontal, 14)
        .padding(.vertical, 12)
        .background(Color.rfCard)
        .cornerRadius(12)
    }
}

struct WarningRow: View {
    let task: RFTask

    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: "exclamationmark.triangle.fill")
                .foregroundColor(.rfError)
                .font(.system(size: 16))
            VStack(alignment: .leading, spacing: 2) {
                Text(task.title)
                    .font(RFFont.callout(.semibold))
                    .foregroundColor(.rfTextPrimary)
                if let due = task.dueDate {
                    Text("Due: \(due, style: .date)")
                        .font(RFFont.caption())
                        .foregroundColor(.rfError)
                }
            }
            Spacer()
        }
        .padding(14)
        .background(Color.rfError.opacity(0.08))
        .cornerRadius(12)
        .overlay(RoundedRectangle(cornerRadius: 12).stroke(Color.rfError.opacity(0.2), lineWidth: 1))
    }
}

struct ProgressSummaryCard: View {
    let done: Int
    let total: Int

    var progress: CGFloat { CGFloat(done) / CGFloat(max(total, 1)) }

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text("\(done) of \(total) tasks done")
                    .font(RFFont.callout())
                    .foregroundColor(.rfTextSecondary)
                Spacer()
                Text("\(Int(progress * 100))%")
                    .font(RFFont.callout(.semibold))
                    .foregroundColor(.rfAccent)
            }
            GeometryReader { geo in
                ZStack(alignment: .leading) {
                    RoundedRectangle(cornerRadius: 6)
                        .fill(Color.rfBackgroundDeep)
                        .frame(height: 10)
                    RoundedRectangle(cornerRadius: 6)
                        .fill(LinearGradient(colors: [.rfAccent, .rfSuccess], startPoint: .leading, endPoint: .trailing))
                        .frame(width: geo.size.width * progress, height: 10)
                        .animation(.spring(response: 0.6, dampingFraction: 0.8), value: progress)
                }
            }
            .frame(height: 10)
        }
        .padding(16)
        .background(Color.rfCard)
        .cornerRadius(14)
        .rfCardShadow()
    }
}

struct EmptyStateRow: View {
    let text: String

    var body: some View {
        Text(text)
            .font(RFFont.callout())
            .foregroundColor(.rfTextDisabled)
            .frame(maxWidth: .infinity)
            .padding(.vertical, 20)
    }
}

struct StatusBadge: View {
    let label: String
    let color: Color

    var body: some View {
        Text(label)
            .font(RFFont.caption(.semibold))
            .foregroundColor(color)
            .padding(.horizontal, 10)
            .padding(.vertical, 4)
            .background(color.opacity(0.12))
            .cornerRadius(8)
    }
}
