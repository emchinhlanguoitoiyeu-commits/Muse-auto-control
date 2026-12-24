import Foundation

@MainActor
final class AppState: ObservableObject {
    @Published var apiURL: String {
        didSet { UserDefaults.standard.set(apiURL, forKey: "apiURL") }
    }
    /// API key is kept in memory only — never persisted, never hardcoded.
    @Published var apiKey: String = ""
    @Published var agents: [Agent] = Agent.seed
    @Published var tasks: [TaskItem] = []
    @Published var events: [TaskEvent] = []
    @Published var connected = false
    @Published var message = "Chế độ demo — chưa kết nối backend"
    @Published var busy = false

    init() {
        apiURL = UserDefaults.standard.string(forKey: "apiURL") ?? "http://localhost:8000"
    }

    private var client: APIClient { APIClient(baseURL: apiURL, apiKey: apiKey) }

    func refresh() async {
        busy = true
        defer { busy = false }
        do {
            let health = try await client.health()
            agents = try await client.agents()
            tasks = try await client.tasks()
            connected = true
            message = "Đã kết nối backend: \(health.status) (\(health.integration))"
        } catch {
            connected = false
            message = "Chưa kết nối: \(error.localizedDescription)"
        }
    }

    func createTask(title: String, worker: String) async {
        do {
            _ = try await client.createTask(title: title, worker: worker)
            await refresh()
        } catch {
            message = "Không tạo được task: \(error.localizedDescription)"
        }
    }

    func setStatus(task: TaskItem, status: String) async {
        do {
            _ = try await client.updateStatus(task: task, status: status)
            await refresh()
            await loadEvents(taskID: task.id)
        } catch {
            message = "Không đổi được trạng thái: \(error.localizedDescription)"
        }
    }

    func loadEvents(taskID: String) async {
        do { events = try await client.events(taskID: taskID) }
        catch { message = "Không tải được nhật ký: \(error.localizedDescription)" }
    }
}
