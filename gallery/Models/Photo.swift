//
//  Photo.swift
//  gallery
//
//  Created by Ahmed Hamed on 04/02/2026.
//

import Foundation

/// Model representing a photo from the Lorem Picsum API
struct Photo: Codable, Identifiable, Equatable, Hashable {
    let id: String
    let author: String
    let width: Int
    let height: Int
    let url: String
    let downloadUrl: String

    enum CodingKeys: String, CodingKey {
        case id, author, width, height, url
        case downloadUrl = "download_url"
    }

    /// Returns a thumbnail URL with specified dimensions
    func thumbnailURL(width: Int = 300, height: Int = 300) -> URL? {
        URL(string: "https://picsum.photos/id/\(id)/\(width)/\(height)")
    }

    /// Returns the high-resolution image URL
    func highResURL(width: Int = 800, height: Int = 800) -> URL? {
        URL(string: "https://picsum.photos/id/\(id)/\(width)/\(height)")
    }

    /// Aspect ratio of the original image
    var aspectRatio: CGFloat {
        guard height > 0 else { return 1 }
        return CGFloat(width) / CGFloat(height)
    }

    /// A stylized description based on the author and image dimensions
    var styledDescription: String {
        let orientation = width > height ? "landscape" : (width < height ? "portrait" : "square")
        return "A beautiful \(orientation) photograph captured by \(author). Original dimensions: \(width) × \(height) pixels."
    }
}

// MARK: - Preview Data
extension Photo {
    static let preview = Photo(
        id: "0",
        author: "Alejandro Escamilla",
        width: 5000,
        height: 3333,
        url: "https://unsplash.com/photos/yC-Yzbqy7PY",
        downloadUrl: "https://picsum.photos/id/0/5000/3333"
    )

    static let previewList: [Photo] = (0..<12).map { index in
        Photo(
            id: "\(index)",
            author: "Artist \(index)",
            width: 1920,
            height: 1080,
            url: "https://unsplash.com/photos/example",
            downloadUrl: "https://picsum.photos/id/\(index)/1920/1080"
        )
    }
}
