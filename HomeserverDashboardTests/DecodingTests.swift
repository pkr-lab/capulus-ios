import XCTest
@testable import Homeserver_Dashboard

final class DecodingTests: XCTestCase {
    private func decode<T: Decodable>(_ type: T.Type, _ json: String) throws -> T {
        try JSONDecoder().decode(type, from: Data(json.utf8))
    }

    func testDashboardPayloadDefaultsToEmptyLists() throws {
        let payload = try decode(DashboardPayload.self, "{}")

        XCTAssertTrue(payload.alerts.isEmpty)
        XCTAssertTrue(payload.hosts.isEmpty)
        XCTAssertTrue(payload.status.isEmpty)
        XCTAssertTrue(payload.serviceActivity.isEmpty)
    }

    func testDashboardPayloadIgnoresUnusedFields() throws {
        let json = #"{"updated_at": 1, "alerts": [{"topic": "t", "title": "a", "time": 5, "poll_id": "x"}]}"#
        let payload = try decode(DashboardPayload.self, json)

        XCTAssertEqual(payload.alerts.first?.id, "t-5-a")
    }

    func testUnknownEnumValuesFallBack() throws {
        let alert = try decode(Alert.self, #"{"level": "panic"}"#)
        let status = try decode(ServiceStatus.self, #"{"name": "n8n", "status": "flapping"}"#)

        XCTAssertEqual(alert.level, .info)
        XCTAssertEqual(status.status, .unknown)
        XCTAssertEqual(status.id, "n8n")
    }

    func testUpdatesResponseReadsSnakeCaseFields() throws {
        let json = #"{"updated_at": 1, "repos": [{"name": "app", "current_version": "1.0", "has_update": true}]}"#
        let update = try XCTUnwrap(try decode(UpdatesResponse.self, json).repos.first)

        XCTAssertEqual(update.id, "app")
        XCTAssertEqual(update.currentVersion, "1.0")
        XCTAssertEqual(update.hasUpdate, true)
        XCTAssertNil(update.latestURL)
    }

    func testMissingFuelPriceAsFalseBecomesNil() throws {
        let json = #"{"ok": true, "prices": {"abc": {"status": "open", "e5": false, "e10": 1.719}}}"#
        let prices = try XCTUnwrap(try decode(TankerkoenigPricesResponse.self, json).prices?["abc"])

        XCTAssertNil(prices.e5)
        XCTAssertEqual(prices.e10, 1.719)
    }
}
