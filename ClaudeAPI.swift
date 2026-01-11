
import Foundation

struct Usage: Codable {
    let fiveHourLimit: Limit
    let sevenDayLimit: Limit
    let extraUsage: ExtraUsage?

    enum CodingKeys: String, CodingKey {
        case fiveHourLimit = "five_hour"
        case sevenDayLimit = "seven_day"
        case extraUsage = "extra_usage"
    }
}

struct Limit: Codable {
    let utilization: Double
    let resetsAt: String

    enum CodingKeys: String, CodingKey {
        case utilization
        case resetsAt = "resets_at"
    }
}

struct ExtraUsage: Codable {
    let isEnabled: Bool
    let monthlyLimit: Double?
    let usedCredits: Double?
    let utilization: Double?

    enum CodingKeys: String, CodingKey {
        case isEnabled = "is_enabled"
        case monthlyLimit = "monthly_limit"
        case usedCredits = "used_credits"
        case utilization
    }
}

enum APIError: Error {
    case invalidURL
    case noData
    case decodingError(Error)
    case authenticationError(String)
    case oauthTokenExpired(String)
}

struct ErrorResponse: Decodable {
    let error: ErrorDetail
}

struct ErrorDetail: Decodable {
    let type: String
    let message: String
    let details: ErrorDetails?
}

struct ErrorDetails: Decodable {
    let error_code: String?
}

class ClaudeAPI {
    private let apiKey: String

    init(apiKey: String) {
        self.apiKey = apiKey
    }

    func fetchUsage(completion: @escaping (Result<Usage, Error>) -> Void) {
        guard let url = URL(string: "https://api.anthropic.com/api/oauth/usage") else {
            completion(.failure(APIError.invalidURL))
            return
        }

        var request = URLRequest(url: url)
        request.httpMethod = "GET"
        request.addValue("Bearer \(apiKey)", forHTTPHeaderField: "Authorization")
        request.addValue("application/json, text/plain, */*", forHTTPHeaderField: "Accept")
        request.addValue("oauth-2025-04-20", forHTTPHeaderField: "anthropic-beta")

        URLSession.shared.dataTask(with: request) { data, response, error in
            if let error = error {
                completion(.failure(error))
                return
            }

            guard let data = data else {
                completion(.failure(APIError.noData))
                return
            }
            
            // // Print the raw response string for debugging
            // if let responseString = String(data: data, encoding: .utf8) {
            //     print("Raw API Response: \(responseString)")
            // }

            do {
                let decoder = JSONDecoder()
                // Try to decode the error response first
                if let errorResponse = try? decoder.decode(ErrorResponse.self, from: data) {
                    if errorResponse.error.details?.error_code == "token_expired" {
                        completion(.failure(APIError.oauthTokenExpired(errorResponse.error.message)))
                    } else {
                        completion(.failure(APIError.authenticationError(errorResponse.error.message)))
                    }
                    return
                }
                
                let usage = try decoder.decode(Usage.self, from: data)
                completion(.success(usage))
            } catch {
                completion(.failure(APIError.decodingError(error)))
            }
        }.resume()
    }
}
