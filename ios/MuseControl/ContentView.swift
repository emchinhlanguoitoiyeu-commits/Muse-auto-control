import SwiftUI

struct ContentView: View {
    @EnvironmentObject var state: AppState

    var body: some View {
        TabView {
            DashboardView()
                .tabItem { Label("Tổng quan", systemImage: "house") }
            AgentsView()
                .tabItem { Label("Agents", systemImage: "person.3") }
            TasksView()
                .tabItem { Label("Tasks", systemImage: "checklist") }
            LogsView()
                .tabItem { Label("Nhật ký", systemImage: "list.bullet.rectangle") }
            SettingsView()
                .tabItem { Label("Kết nối", systemImage: "gearshape") }
        }
    }
}

private struct Metric: View {
    let label: String
    let value: String
    var body: some View {
        VStack(alignment: .leading) {
            Text(value).font(.largeTitle.bold())
            Text(label).font(.caption).foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding()
        .background(.thinMaterial, in: RoundedRectangle(cornerRadius: 14))
    }
}

struct DashboardView: View {
    @EnvironmentObject var state: AppState

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 14) {
                    Text(state.message).font(.footnote).foregroundStyle(.secondary)
                    HStack {
                        Metric(label: "Agents", value: "\(state.agents.count)")
                        Metric(label: "Tasks", value: "\(state.tasks.count)")
                        Metric(label: "Đang chạy",
                               value: "\(state.tasks.filter { $0.status == "RUNNING" }.count)")
                    }
                    GroupBox("CEO CONTROL CENTER") {
                        VStack(alignment: .leading, spacing: 8) {
                            Text("Muse CEO phân công và theo dõi 7 worker. Worker không tự giao việc hoặc tự duyệt.")
                            Text("Muse connector: NOT_AVAILABLE nếu chưa có tích hợp chính thức.")
                                .font(.footnote).foregroundStyle(.secondary)
                            Button(state.busy ? "Đang đồng bộ…" : "Đồng bộ backend") {
                                Task { await state.refresh() }
                            }
                            .buttonStyle(.borderedProminent)
                            .disabled(state.busy)
                        }
                        .frame(maxWidth: .infinity, alignment: .leading)
                    }
                    Text("Quy trình").font(.headline)
                    ForEach(["01  Kịch bản", "02  Storyboard", "03  Prompt",
                             "04  Sản xuất A/B", "05  QC 3 vòng", "06  Hậu kỳ & xuất MP4"],
                            id: \.self) { Text($0) }
                }
                .padding()
            }
            .navigationTitle("MUSE AI CONTROL")
            .toolbar {
                Text(state.connected ? "ONLINE" : "DEMO")
                    .font(.caption.bold())
                    .foregroundStyle(state.connected ? .green : .orange)
            }
            .refreshable { await state.refresh() }
        }
    }
}

struct AgentsView: View {
    @EnvironmentObject var state: AppState

    var body: some View {
        NavigationStack {
            List(state.agents) { agent in
                VStack(alignment: .leading, spacing: 4) {
                    Text("\(agent.name) · \(agent.id)").font(.headline)
                    Text(agent.role).foregroundStyle(.secondary)
                    Text("\(agent.status) · \(agent.integrationStatus)")
                        .font(.caption).foregroundStyle(.secondary)
                }
            }
            .navigationTitle("8 Muse")
            .refreshable { await state.refresh() }
        }
    }
}

struct TasksView: View {
    @EnvironmentObject var state: AppState
    @State private var showingCreate = false
    @State private var title = ""
    @State private var worker = "MUSE-02"

    private let statuses = ["QUEUED", "RUNNING", "WAITING_QUOTA", "QC_PENDING",
                            "NEEDS_REVISION", "APPROVED", "FAILED", "CANCELLED"]

    var body: some View {
        NavigationStack {
            Group {
                if state.tasks.isEmpty {
                    ContentUnavailableView("Chưa có nhiệm vụ",
                                           systemImage: "checklist",
                                           description: Text("Nhấn + để tạo task."))
                } else {
                    List(state.tasks) { task in
                        VStack(alignment: .leading, spacing: 4) {
                            Text(task.title).font(.headline)
                            Text("Giao: \(task.assignedTo) · \(task.priority) · v\(task.version)")
                                .font(.footnote).foregroundStyle(.secondary)
                            Menu(task.status) {
                                ForEach(statuses, id: \.self) { status in
                                    Button(status) {
                                        Task { await state.setStatus(task: task, status: status) }
                                    }
                                }
                            }
                            .font(.caption.bold())
                        }
                    }
                }
            }
            .navigationTitle("Nhiệm vụ")
            .toolbar {
                Button { showingCreate = true } label: { Image(systemName: "plus") }
            }
            .refreshable { await state.refresh() }
            .sheet(isPresented: $showingCreate) {
                NavigationStack {
                    Form {
                        TextField("Tên nhiệm vụ", text: $title)
                        Picker("Giao cho", selection: $worker) {
                            ForEach(state.agents.filter { $0.id != "MUSE-CEO" }) { agent in
                                Text("\(agent.id) — \(agent.role)").tag(agent.id)
                            }
                        }
                    }
                    .navigationTitle("Tạo nhiệm vụ")
                    .toolbar {
                        ToolbarItem(placement: .cancellationAction) {
                            Button("Hủy") { showingCreate = false }
                        }
                        ToolbarItem(placement: .confirmationAction) {
                            Button("Tạo") {
                                let name = title.trimmingCharacters(in: .whitespaces)
                                guard !name.isEmpty else { return }
                                showingCreate = false
                                title = ""
                                Task { await state.createTask(title: name, worker: worker) }
                            }
                        }
                    }
                }
            }
        }
    }
}

struct LogsView: View {
    @EnvironmentObject var state: AppState
    @State private var selectedTaskID = ""

    var body: some View {
        NavigationStack {
            VStack {
                Picker("Task", selection: $selectedTaskID) {
                    Text("Chọn task").tag("")
                    ForEach(state.tasks) { task in
                        Text(task.title).tag(task.id)
                    }
                }
                .pickerStyle(.menu)
                .padding(.horizontal)
                .onChange(of: selectedTaskID) { id in
                    guard !id.isEmpty else { return }
                    Task { await state.loadEvents(taskID: id) }
                }
                if state.events.isEmpty {
                    Spacer()
                    Text("Chưa có nhật ký. Kết nối backend rồi chọn task.")
                        .foregroundStyle(.secondary)
                    Spacer()
                } else {
                    List(state.events) { event in
                        VStack(alignment: .leading, spacing: 4) {
                            Text(event.eventType).font(.headline)
                            Text(event.details)
                            Text("\(event.actor) · \(event.createdAt)")
                                .font(.caption).foregroundStyle(.secondary)
                        }
                    }
                }
            }
            .navigationTitle("Nhật ký")
        }
    }
}

struct SettingsView: View {
    @EnvironmentObject var state: AppState

    var body: some View {
        NavigationStack {
            Form {
                Section("Backend") {
                    TextField("API URL", text: $state.apiURL)
                        .textInputAutocapitalization(.never)
                        .autocorrectionDisabled()
                        .keyboardType(.URL)
                    SecureField("API key (nếu đã bật)", text: $state.apiKey)
                    Button(state.busy ? "Đang kết nối…" : "Connect & Sync") {
                        Task { await state.refresh() }
                    }
                    .disabled(state.busy)
                }
                Section {
                    Text(state.message).font(.footnote)
                    Text("Simulator: http://localhost:8000\nĐiện thoại thật: http://IP-máy-tính:8000\nProduction: chỉ dùng HTTPS.")
                        .font(.footnote).foregroundStyle(.secondary)
                    Text("API key chỉ giữ trong bộ nhớ, không lưu xuống thiết bị.")
                        .font(.caption).foregroundStyle(.secondary)
                }
            }
            .navigationTitle("Kết nối")
        }
    }
}
