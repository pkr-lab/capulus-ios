import Foundation

enum PegelError: LocalizedError {
    case requestFailed

    var errorDescription: String? {
        "Pegelstand konnte nicht geladen werden."
    }
}

final class PegelAPIClient {
    static let shared = PegelAPIClient()

    func getCurrentMeasurement() async throws -> PegelMeasurement {
        let url = Constants.Pegel.baseURL
            .appendingPathComponent("stations")
            .appendingPathComponent(Constants.Pegel.stationUUID)
            .appendingPathComponent("W")
            .appendingPathComponent("currentmeasurement.json")

        return try await HomeserverHTTP.publicJSON(from: url, badStatus: { _ in PegelError.requestFailed })
    }
}
