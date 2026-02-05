//
//  PhotoService.swift
//  gallery
//
//  Created by Ahmed Hamed on 04/02/2026.
//

import Foundation

/// Errors that can occur when fetching photos
enum PhotoServiceError: LocalizedError {
    case invalidURL
    case networkError(Error)
    case decodingError(Error)
    case invalidResponse

    var errorDescription: String? {
        switch self {
        case .invalidURL:
            return "Invalid URL configuration"
        case .networkError(let error):
            return "Network error: \(error.localizedDescription)"
        case .decodingError(let error):
            return "Failed to decode response: \(error.localizedDescription)"
        case .invalidResponse:
            return "Invalid server response"
        }
    }
}

/// Protocol defining the photo fetching capabilities
protocol PhotoServiceProtocol {
    func fetchPhotos(page: Int, limit: Int) async throws -> [Photo]
}

/// Service responsible for fetching photos from the Lorem Picsum API
final class PhotoService: PhotoServiceProtocol {
    private let baseURL = "https://picsum.photos/v2/list"
    private let session: URLSession

    init(session: URLSession = .shared) {
        self.session = session
    }

    /// Fetches a paginated list of photos from the Lorem Picsum API
    /// - Parameters:
    ///   - page: The page number to fetch (1-indexed)
    ///   - limit: The number of photos per page
    /// - Returns: An array of Photo objects
    func fetchPhotos(page: Int = 1, limit: Int = 30) async throws -> [Photo] {
        guard var urlComponents = URLComponents(string: baseURL) else {
            throw PhotoServiceError.invalidURL
        }

        urlComponents.queryItems = [
            URLQueryItem(name: "page", value: "\(page)"),
            URLQueryItem(name: "limit", value: "\(limit)")
        ]

        guard let url = urlComponents.url else {
            throw PhotoServiceError.invalidURL
        }

        do {
            let (data, response) = try await session.data(from: url)

            guard let httpResponse = response as? HTTPURLResponse,
                  (200...299).contains(httpResponse.statusCode) else {
                throw PhotoServiceError.invalidResponse
            }

            let decoder = JSONDecoder()
            let photos = try decoder.decode([Photo].self, from: data)
            return photos

        } catch let error as PhotoServiceError {
            throw error
        } catch let error as DecodingError {
            throw PhotoServiceError.decodingError(error)
        } catch {
            throw PhotoServiceError.networkError(error)
        }
    }
}
