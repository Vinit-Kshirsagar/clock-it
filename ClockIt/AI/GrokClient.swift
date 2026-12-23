import Foundation

enum GrokClientError: LocalizedError {
    case missingKey
    case badResponse(String)
    case decoding

    var errorDescription: String? {
        switch self {
        case .missingKey: return "Add an XAI_API_KEY in Settings to generate wallpaper styles."
        case .badResponse(let message): return message
        case .decoding: return "The style response could not be read."
        }
    }
}

struct GrokClient {
    var apiKey: String
    var session: URLSession = .shared

    func completeJSON(system: String, userText: String, imageJPEG: Data?, schemaName: String, schema: [String: Any]) async throws -> Data {
        let hosts = ["https://api.grok.com/v1/responses", "https://api.x.ai/v1/responses"]
        var lastError: Error = GrokClientError.badResponse("No API host responded.")
        for host in hosts {
            do {
                return try await post(url: host, system: system, userText: userText, imageJPEG: imageJPEG, schemaName: schemaName, schema: schema)
            } catch {
                lastError = error
            }
        }
        throw lastError
    }

    private func post(url: String, system: String, userText: String, imageJPEG: Data?, schemaName: String, schema: [String: Any]) async throws -> Data {
        guard let endpoint = URL(string: url) else { throw GrokClientError.badResponse("Invalid API URL.") }
        var userContent: [[String: Any]] = []
        if let imageJPEG {
            userContent.append([
                "type": "input_image",
                "image_url": "data:image/jpeg;base64,\(imageJPEG.base64EncodedString())",
                "detail": "high"
            ])
        }
        userContent.append([
            "type": "input_text",
            "text": userText
        ])

        let body: [String: Any] = [
            "model": "grok-4.7",
            "input": [
                ["role": "system", "content": system],
                ["role": "user", "content": userContent]
            ],
            "text": [
                "format": [
                    "type": "json_schema",
                    "name": schemaName,
                    "schema": schema
                ]
            ]
        ]

        var request = URLRequest(url: endpoint)
        request.httpMethod = "POST"
        request.timeoutInterval = 120
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        request.setValue("Bearer \(apiKey)", forHTTPHeaderField: "Authorization")
        request.httpBody = try JSONSerialization.data(withJSONObject: body)

        let (data, response) = try await session.data(for: request)
        let status = (response as? HTTPURLResponse)?.statusCode ?? 0
        guard (200..<300).contains(status) else {
            let message = String(data: data, encoding: .utf8) ?? "HTTP \(status)"
            throw GrokClientError.badResponse(message)
        }
        return try extractJSONText(from: data)
    }

    private func extractJSONText(from data: Data) throws -> Data {
        let object = try JSONSerialization.jsonObject(with: data) as? [String: Any]
        if let outputText = object?["output_text"] as? String, let encoded = outputText.data(using: .utf8) {
            return encoded
        }
        if let output = object?["output"] as? [[String: Any]] {
            for item in output {
                if let content = item["content"] as? [[String: Any]] {
                    for part in content {
                        if let text = part["text"] as? String, let encoded = text.data(using: .utf8) {
                            return encoded
                        }
                    }
                }
            }
        }
        throw GrokClientError.decoding
    }
}
