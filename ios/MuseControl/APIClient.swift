import Foundation

enum APIError: LocalizedError {
    case invalidURL
    case http(Int, String)

    var errorDescription: String? {
        switch self {
        case .invalidURL: return "API URL không hợp lệ"
        case .http(let code, let body): return "HTTP \(code): \(body)"
        }
    }
}

struct APIClient {
    let baseURL: String
    let apiKey: String

    func health() async throws -> Health { try await get("/health") }
    func agents() async throws -> [Agent] { try await get("/api/v1/agents") }
    func tasks() async throws -> [TaskItem] { try await get("/api/v1/tasks") }
    func events(taskID: String) async throws -> [TaskEvent] {
        try await get("/api/v1/tasks/\(taskID)/events")
    }

    func createTask(title: String, worker: String) async throws -> TaskItem {
        try await send("/api/v1/tasks", method: "POST",
                       body: CreateTaskRequest(title: title, assignedTo: worker,
                                               priority: "NORMAL", status: "QUEUED"))
    }

    func updateStatus(task: TaskItem, status: String) async throws -> TaskItem {
        try await send("/api/v1/tasks/\(task.id)/status", method: "PATCH",
                       body: UpdateStatusRequest(status: status, expectedVersion: task.version))
    }

    private func get<T: Decodable>(_ path: String) async throws -> T {
        let data = try await request(path, method: "GET", body: nil)
        return try JSONDecoder().decode(T.self, from: data)
    }

    private func send<B: Encodable, T: Decodable>(_ path: String, method: String, body: B) async throws -> T {
        let data = try await request(path, method: method, body: try JSONEncoder().encode(body))
        return try JSONDecoder().decode(T.self, from: data)
    }

    private func request(_ path: String, method: String, body: Data?) async throws -> Data {
        let trimmed = baseURL.trimmingCharacters(in: .whitespacesAndNewlines)
            .trimmingCharacters(in: CharacterSet(charactersIn: "/"))
        guard let url = URL(string: trimmed + path) else { throw APIError.invalidURL }
        var req = URLRequest(url: url, timeoutInterval: 8)
        req.httpMethod = method
        req.setValue("application/json", forHTTPHeaderField: "Accept")
        if !apiKey.isEmpty { req.setValue(apiKey, forHTTPHeaderField: "X-API-Key") }
        if let body {
            req.httpBody = body
            req.setValue("application/json", forHTTPHeaderField: "Content-Type")
        }
        let (data, response) = try await URLSession.shared.data(for: req)
        let code = (response as? HTTPURLResponse)?.statusCode ?? 0
        guard (200...299).contains(code) else {
            throw APIError.http(code, String(data: data, encoding: .utf8) ?? "")
        }
        return data
    }
}
