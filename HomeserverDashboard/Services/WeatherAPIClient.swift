import Foundation

enum WeatherError: LocalizedError {
    case requestFailed

    var errorDescription: String? {
        "Wetter konnte nicht geladen werden."
    }
}

final class WeatherAPIClient {
    static let shared = WeatherAPIClient()

    func getForecast() async throws -> WeatherForecast {
        var components = URLComponents(url: Constants.Weather.openMeteoForecastURL, resolvingAgainstBaseURL: false)!
        components.queryItems = [
            URLQueryItem(name: "latitude", value: Constants.Weather.latitude),
            URLQueryItem(name: "longitude", value: Constants.Weather.longitude),
            URLQueryItem(name: "current", value: "temperature_2m"),
            URLQueryItem(name: "daily", value: "temperature_2m_max,temperature_2m_min,weathercode,precipitation_probability_max,windspeed_10m_max,sunrise,sunset"),
            URLQueryItem(name: "timezone", value: Constants.timeZoneIdentifier),
            URLQueryItem(name: "forecast_days", value: "2"),
        ]

        return try await HomeserverHTTP.publicJSON(from: components.url!, badStatus: { _ in WeatherError.requestFailed })
    }
}
