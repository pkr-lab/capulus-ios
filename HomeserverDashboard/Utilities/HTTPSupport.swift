import Foundation

enum HomeserverHTTP {
    static let session: URLSession = {
        let config = URLSessionConfiguration.default
        config.timeoutIntervalForRequest = Constants.requestTimeout
        config.waitsForConnectivity = false
        return URLSession(configuration: config, delegate: MTLSDelegate(), delegateQueue: nil)
    }()

    static let publicSession: URLSession = {
        let config = URLSessionConfiguration.default
        config.timeoutIntervalForRequest = Constants.requestTimeout
        return URLSession(configuration: config)
    }()

    static func data(for request: URLRequest, session: URLSession = HomeserverHTTP.session) async throws -> (Data, URLResponse) {
        try await Task { try await session.data(for: request) }.value
    }

    static func publicData(from url: URL, badStatus: (Int) -> Error) async throws -> Data {
        let (data, response) = try await publicSession.data(from: url)
        let status = (response as? HTTPURLResponse)?.statusCode ?? -1
        guard status == 200 else {
            throw badStatus(status)
        }
        return data
    }

    static func publicJSON<T: Decodable>(from url: URL, badStatus: (Int) -> Error) async throws -> T {
        let data = try await publicData(from: url, badStatus: badStatus)
        return try JSONDecoder().decode(T.self, from: data)
    }

    static func successResponse(_ response: URLResponse, data: Data) throws -> HTTPURLResponse {
        guard let httpResponse = response as? HTTPURLResponse, (200..<300).contains(httpResponse.statusCode) else {
            let status = (response as? HTTPURLResponse)?.statusCode ?? -1
            let message = (try? JSONDecoder().decode(APIErrorBody.self, from: data))?.error
            throw APIError.badResponse(statusCode: status, message: message)
        }
        return httpResponse
    }

    static func bearerToken(_ read: () throws -> String) throws -> String {
        do {
            return try read()
        } catch KeychainError.notFound {
            throw APIError.missingToken
        }
    }
}

struct APIErrorBody: Decodable {
    let error: String
}

struct WakeRequestBody: Encodable {
    let target: String
}
