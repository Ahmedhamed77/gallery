//
//  PhotoThumbnailView.swift
//  gallery
//
//  Created by Ahmed Hamed on 04/02/2026.
//

import SwiftUI

/// A view displaying a photo thumbnail with loading states
struct PhotoThumbnailView: View {
    let photo: Photo
    let size: CGFloat

    @State private var isPressed = false

    private var thumbnailSize: Int {
        Int(size * UIScreen.main.scale)
    }

    var body: some View {
        AsyncImage(url: photo.thumbnailURL(width: thumbnailSize, height: thumbnailSize)) { phase in
            switch phase {
            case .empty:
                SkeletonCell()
            case .success(let image):
                image
                    .resizable()
                    .aspectRatio(contentMode: .fill)
                    .frame(width: size, height: size)
                    .clipShape(RoundedRectangle(cornerRadius: 12))
                    .shadow(color: .black.opacity(0.1), radius: 4, x: 0, y: 2)
            case .failure:
                failureView
            @unknown default:
                SkeletonCell()
            }
        }
        .frame(width: size, height: size)
        .scaleEffect(isPressed ? 0.95 : 1.0)
        .animation(.spring(response: 0.3, dampingFraction: 0.6), value: isPressed)
    }

    private var failureView: some View {
        RoundedRectangle(cornerRadius: 12)
            .fill(Color(.systemGray6))
            .frame(width: size, height: size)
            .overlay(
                VStack(spacing: 8) {
                    Image(systemName: "photo")
                        .font(.title2)
                        .foregroundStyle(.secondary)
                    Text("Failed to load")
                        .font(.caption2)
                        .foregroundStyle(.tertiary)
                }
            )
    }
}

#Preview {
    PhotoThumbnailView(photo: .preview, size: 150)
        .padding()
}
