//
//  GalleryViewModel.swift
//  gallery
//
//  Created by Ahmed Hamed on 04/02/2026.
//

import Combine
import Foundation
import SwiftUI

/// Enum representing the current state of data loading
enum LoadingState: Equatable {
    case idle
    case loading
    case loaded
    case error(String)
}

/// Enum for grid column configurations
enum GridColumns: Int, CaseIterable {
    case two = 2
    case four = 4

    var next: GridColumns {
        switch self {
        case .two: return .four
        case .four: return .two
        }
    }

    var iconName: String {
        switch self {
        case .two: return "square.grid.2x2"
        case .four: return "square.grid.3x3"
        }
    }

    var gridItems: [GridItem] {
        Array(repeating: GridItem(.flexible(), spacing: 8), count: rawValue)
    }
}

/// ViewModel for the Gallery screen following MVVM architecture
@MainActor
final class GalleryViewModel: ObservableObject {
    // MARK: - Published Properties

    @Published private(set) var photos: [Photo] = []
    @Published private(set) var loadingState: LoadingState = .idle
    @Published var gridColumns: GridColumns = .two

    // MARK: - Private Properties

    private let photoService: PhotoServiceProtocol
    private var currentPage = 1
    private let photosPerPage = 30
    private var hasMorePhotos = true

    // MARK: - Computed Properties

    var isLoading: Bool {
        loadingState == .loading
    }

    var showSkeleton: Bool {
        loadingState == .loading && photos.isEmpty
    }

    var errorMessage: String? {
        if case .error(let message) = loadingState {
            return message
        }
        return nil
    }

    // MARK: - Initialization

    init(photoService: PhotoServiceProtocol = PhotoService()) {
        self.photoService = photoService
    }

    // MARK: - Public Methods

    /// Fetches the initial set of photos
    func loadPhotos() async {
        guard loadingState != .loading else { return }

        loadingState = .loading
        currentPage = 1
        hasMorePhotos = true

        do {
            let fetchedPhotos = try await photoService.fetchPhotos(page: currentPage, limit: photosPerPage)
            photos = fetchedPhotos
            hasMorePhotos = fetchedPhotos.count == photosPerPage
            loadingState = .loaded
        } catch {
            loadingState = .error(error.localizedDescription)
        }
    }

    /// Loads more photos for infinite scrolling
    func loadMorePhotosIfNeeded(currentPhoto: Photo) async {
        guard let lastPhoto = photos.last,
              lastPhoto.id == currentPhoto.id,
              hasMorePhotos,
              loadingState != .loading else {
            return
        }

        currentPage += 1
        loadingState = .loading

        do {
            let fetchedPhotos = try await photoService.fetchPhotos(page: currentPage, limit: photosPerPage)
            photos.append(contentsOf: fetchedPhotos)
            hasMorePhotos = fetchedPhotos.count == photosPerPage
            loadingState = .loaded
        } catch {
            currentPage -= 1
            loadingState = .error(error.localizedDescription)
        }
    }

    /// Toggles between 2 and 4 column layouts
    func toggleGridColumns() {
        withAnimation(.spring(response: 0.4, dampingFraction: 0.75)) {
            gridColumns = gridColumns.next
        }
    }

    /// Refreshes the photo list
    func refresh() async {
        await loadPhotos()
    }
}
