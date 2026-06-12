import Foundation

public enum HiveAPIError: Error {
    case unauthorized
    case notFound
    case networkError(Error)
    case decodingError
}
