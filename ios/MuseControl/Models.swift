import Foundation

struct Agent: Identifiable, Codable, Hashable {
    let id: String
    let name: String
    let role: String
    let status: String
    let integrationStatus: String

    enum CodingKeys: String, CodingKey {
        case id, name, role, status
        case integrationStatus = "integration_status"
    }

    static let seed: [Agent] = [
        Agent(id: "MUSE-CEO", name: "Muse CEO", role: "CEO / Điều phối", status: "CONFIGURED", integrationStatus: "NOT_AVAILABLE"),
        Agent(id: "MUSE-02", name: "Muse 02", role: "Script / Kịch bản", status: "CONFIGURED", integrationStatus: "NOT_AVAILABLE"),
        Agent(id: "MUSE-03", name: "Muse 03", role: "Storyboard / Phân cảnh", status: "CONFIGURED", integrationStatus: "NOT_AVAILABLE"),
        Agent(id: "MUSE-04", name: "Muse 04", role: "Prompt / Chuẩn hóa prompt", status: "CONFIGURED", integrationStatus: "NOT_AVAILABLE"),
        Agent(id: "MUSE-05", name: "Muse 05", role: "Production A", status: "CONFIGURED", integrationStatus: "NOT_AVAILABLE"),
        Agent(id: "MUSE-06", name: "Muse 06", role: "Production B", status: "CONFIGURED", integrationStatus: "NOT_AVAILABLE"),
        Agent(id: "MUSE-07", name: "Muse 07", role: "QC / Kiểm tra chất lượng", status: "CONFIGURED", integrationStatus: "NOT_AVAILABLE"),
        Agent(id: "MUSE-08", name: "Muse 08", role: "Post-production / Hậu kỳ", status: "CONFIGURED", integrationStatus: "NOT_AVAILABLE")
    ]
}

struct TaskItem: Identifiable, Codable, Hashable {
    let id: String
    let title: String
    let assignedTo: String
    let priority: String
    let status: String
    let version: Int
    let createdAt: String

    enum CodingKeys: String, CodingKey {
        case id, title, priority, status, version
        case assignedTo = "assigned_to"
        case createdAt = "created_at"
    }
}

struct TaskEvent: Identifiable, Codable, Hashable {
    let id: String
    let eventType: String
    let actor: String
    let details: String
    let createdAt: String

    enum CodingKeys: String, CodingKey {
        case id, actor, details
        case eventType = "event_type"
        case createdAt = "created_at"
    }
}

struct Health: Codable {
    let status: String
    let service: String
    let integration: String
}

struct CreateTaskRequest: Encodable {
    let title: String
    let assignedTo: String
    let priority: String
    let status: String

    enum CodingKeys: String, CodingKey {
        case title, priority, status
        case assignedTo = "assigned_to"
    }
}

struct UpdateStatusRequest: Encodable {
    let status: String
    let expectedVersion: Int

    enum CodingKeys: String, CodingKey {
        case status
        case expectedVersion = "expected_version"
    }
}
