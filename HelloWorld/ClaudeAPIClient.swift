import UIKit

/// Calls the Anthropic Messages API with a base64-encoded image and returns a short description.
/// Set your API key in ANTHROPIC_API_KEY environment variable, or replace the placeholder below.
struct ClaudeAPIClient {

    // MARK: - Configuration

    static var apiKey: String {
        Bundle.main.object(forInfoDictionaryKey: "ANTHROPIC_API_KEY") as? String ?? ""
    }

    // MARK: - Public

    static func describeImage(_ image: UIImage) async throws -> String {
        let resized = image.resizedForAPI()
        guard let jpeg = resized.jpegData(compressionQuality: 0.85) else {
            throw APIError.imageEncodingFailed
        }

        var request = URLRequest(url: URL(string: "https://api.anthropic.com/v1/messages")!)
        request.httpMethod = "POST"
        request.setValue(apiKey,       forHTTPHeaderField: "x-api-key")
        request.setValue("2023-06-01", forHTTPHeaderField: "anthropic-version")
        request.setValue("application/json", forHTTPHeaderField: "content-type")
        request.httpBody = try JSONSerialization.data(withJSONObject: [
            "model": "claude-opus-4-6",
            "max_tokens": 512,
            "messages": [[
                "role": "user",
                "content": [
                    [
                        "type": "image",
                        "source": [
                            "type": "base64",
                            "media_type": "image/jpeg",
                            "data": jpeg.base64EncodedString()
                        ]
                    ],
                    [
                        "type": "text",
                        "text": "Describe this photo in 2-3 sentences."
                    ]
                ]
            ]]
        ])

        return try await withRetry { try await Self.send(request) }
    }

    // MARK: - Private

    private static func send(_ request: URLRequest) async throws -> String {
        let (data, response) = try await URLSession.shared.data(for: request)
        guard let http = response as? HTTPURLResponse else {
            throw APIError.badResponse(0)
        }
        guard http.statusCode == 200 else {
            let body = String(data: data, encoding: .utf8) ?? ""
            throw APIError.badResponse(http.statusCode, body)
        }
        let decoded = try JSONDecoder().decode(MessagesResponse.self, from: data)
        return decoded.content.first(where: { $0.type == "text" })?.text ?? ""
    }

    /// Retries on 5xx errors up to 3 times with exponential backoff.
    private static func withRetry<T>(
        attempts: Int = 3,
        operation: () async throws -> T
    ) async throws -> T {
        var delay: UInt64 = 1_000_000_000  // 1 second
        for attempt in 1...attempts {
            do {
                return try await operation()
            } catch APIError.badResponse(let code, _) where code >= 500 && attempt < attempts {
                try await Task.sleep(nanoseconds: delay)
                delay *= 2
            }
        }
        return try await operation()
    }

    // MARK: - Errors

    enum APIError: LocalizedError {
        case imageEncodingFailed
        case badResponse(Int, String = "")

        var errorDescription: String? {
            switch self {
            case .imageEncodingFailed:
                return "Could not encode image."
            case .badResponse(let code, let body):
                return "API error \(code)\(body.isEmpty ? "" : ": \(body.prefix(120))")"
            }
        }
    }

    // MARK: - Codable

    private struct MessagesResponse: Decodable {
        let content: [Block]
        struct Block: Decodable {
            let type: String
            let text: String?
        }
    }
}

// MARK: - UIImage resize helper

private extension UIImage {
    /// Downscales to fit within maxDimension × maxDimension without upscaling.
    func resizedForAPI(maxDimension: CGFloat = 1024) -> UIImage {
        let scale = min(maxDimension / size.width, maxDimension / size.height, 1.0)
        guard scale < 1.0 else { return self }
        let newSize = CGSize(width: (size.width  * scale).rounded(),
                             height: (size.height * scale).rounded())
        return UIGraphicsImageRenderer(size: newSize).image { _ in
            draw(in: CGRect(origin: .zero, size: newSize))
        }
    }
}
