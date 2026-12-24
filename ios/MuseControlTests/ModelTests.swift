import XCTest
@testable import MuseControl

final class ModelTests: XCTestCase {
    func testSeedHasEightAgentsWithOneCEO() {
        XCTAssertEqual(Agent.seed.count, 8)
        XCTAssertEqual(Agent.seed.filter { $0.id == "MUSE-CEO" }.count, 1)
    }

    func testAgentDecodesSnakeCase() throws {
        let json = #"{"id":"MUSE-02","name":"Muse 02","role":"Script","status":"CONFIGURED","integration_status":"NOT_AVAILABLE"}"#
        let agent = try JSONDecoder().decode(Agent.self, from: Data(json.utf8))
        XCTAssertEqual(agent.integrationStatus, "NOT_AVAILABLE")
    }
}
