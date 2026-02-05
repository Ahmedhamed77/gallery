//
//  PhotoDetailView.swift
//  gallery
//
//  Created by Ahmed Hamed on 04/02/2026.
//

import SwiftUI

/// Detail view displaying a high-resolution image with author information
struct PhotoDetailView: View {
    let photo: Photo

    @State private var imageLoaded = false
    @State private var showFullScreen = false

    var body: some View {
        ScrollView {
            VStack(spacing: 24) {
                imageSection
                infoSection
                Spacer(minLength: 40)
            }
        }
        .background(Color(.systemGroupedBackground))
        .navigationTitle("Photo Details")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                ShareLink(
                    item: URL(string: photo.downloadUrl) ?? URL(string: "https://picsum.photos")!,
                    subject: Text("Photo by \(photo.author)"),
                    message: Text("Check out this amazing photo by \(photo.author)!")
                ) {
                    Image(systemName: "square.and.arrow.up")
                }
            }
        }
        .fullScreenCover(isPresented: $showFullScreen) {
            FullScreenImageView(photo: photo)
        }
    }

    // MARK: - Image Section

    private var imageSection: some View {
        AsyncImage(url: photo.highResURL(width: 1200, height: 1200)) { phase in
            switch phase {
            case .empty:
                loadingPlaceholder
            case .success(let image):
                image
                    .resizable()
                    .aspectRatio(photo.aspectRatio, contentMode: .fit)
                    .clipShape(RoundedRectangle(cornerRadius: 16))
                    .shadow(color: .black.opacity(0.15), radius: 12, x: 0, y: 6)
                    .onAppear {
                        withAnimation(.easeOut(duration: 0.3)) {
                            imageLoaded = true
                        }
                    }
                    .onTapGesture {
                        showFullScreen = true
                    }
            case .failure:
                failurePlaceholder
            @unknown default:
                loadingPlaceholder
            }
        }
        .padding(.horizontal)
        .padding(.top, 8)
    }

    private var loadingPlaceholder: some View {
        RoundedRectangle(cornerRadius: 16)
            .fill(Color(.systemGray5))
            .aspectRatio(photo.aspectRatio, contentMode: .fit)
            .overlay(
                ProgressView()
                    .scaleEffect(1.2)
            )
            .shimmer()
    }

    private var failurePlaceholder: some View {
        RoundedRectangle(cornerRadius: 16)
            .fill(Color(.systemGray6))
            .aspectRatio(photo.aspectRatio, contentMode: .fit)
            .overlay(
                VStack(spacing: 12) {
                    Image(systemName: "exclamationmark.triangle")
                        .font(.largeTitle)
                        .foregroundStyle(.secondary)
                    Text("Failed to load image")
                        .font(.subheadline)
                        .foregroundStyle(.tertiary)
                }
            )
    }

    // MARK: - Info Section

    private var infoSection: some View {
        VStack(spacing: 16) {
            authorCard
            descriptionCard
            dimensionsCard
        }
        .padding(.horizontal)
        .opacity(imageLoaded ? 1 : 0.6)
        .animation(.easeOut(duration: 0.4).delay(0.1), value: imageLoaded)
    }

    private var authorCard: some View {
        HStack(spacing: 16) {
            authorAvatar
            VStack(alignment: .leading, spacing: 4) {
                Text("Photographer")
                    .font(.caption)
                    .foregroundStyle(.secondary)
                    .textCase(.uppercase)
                    .tracking(0.5)
                Text(photo.author)
                    .font(.title2)
                    .fontWeight(.semibold)
                    .foregroundStyle(.primary)
            }
            Spacer()
        }
        .padding()
        .background(Color(.systemBackground))
        .clipShape(RoundedRectangle(cornerRadius: 16))
        .shadow(color: .black.opacity(0.05), radius: 8, x: 0, y: 2)
    }

    private var authorAvatar: some View {
        ZStack {
            Circle()
                .fill(
                    LinearGradient(
                        colors: [.blue, .purple],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
                .frame(width: 56, height: 56)

            Text(photo.author.prefix(1).uppercased())
                .font(.title2)
                .fontWeight(.bold)
                .foregroundStyle(.white)
        }
    }

    private var descriptionCard: some View {
        VStack(alignment: .leading, spacing: 12) {
            Label("About", systemImage: "text.alignleft")
                .font(.subheadline)
                .fontWeight(.medium)
                .foregroundStyle(.secondary)

            Text(photo.styledDescription)
                .font(.body)
                .foregroundStyle(.primary)
                .lineSpacing(4)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding()
        .background(Color(.systemBackground))
        .clipShape(RoundedRectangle(cornerRadius: 16))
        .shadow(color: .black.opacity(0.05), radius: 8, x: 0, y: 2)
    }

    private var dimensionsCard: some View {
        HStack(spacing: 0) {
            dimensionItem(title: "Width", value: "\(photo.width)px", icon: "arrow.left.and.right")
            Divider()
                .frame(height: 40)
            dimensionItem(title: "Height", value: "\(photo.height)px", icon: "arrow.up.and.down")
            Divider()
                .frame(height: 40)
            dimensionItem(title: "ID", value: "#\(photo.id)", icon: "number")
        }
        .padding(.vertical, 16)
        .background(Color(.systemBackground))
        .clipShape(RoundedRectangle(cornerRadius: 16))
        .shadow(color: .black.opacity(0.05), radius: 8, x: 0, y: 2)
    }

    private func dimensionItem(title: String, value: String, icon: String) -> some View {
        VStack(spacing: 6) {
            Image(systemName: icon)
                .font(.caption)
                .foregroundStyle(.secondary)
            Text(value)
                .font(.subheadline)
                .fontWeight(.semibold)
            Text(title)
                .font(.caption2)
                .foregroundStyle(.tertiary)
        }
        .frame(maxWidth: .infinity)
    }
}

/// Full screen image viewer with zoom capability
struct FullScreenImageView: View {
    let photo: Photo
    @Environment(\.dismiss) private var dismiss

    @State private var scale: CGFloat = 1.0
    @State private var lastScale: CGFloat = 1.0

    var body: some View {
        NavigationStack {
            GeometryReader { geometry in
                AsyncImage(url: photo.highResURL(width: 1600, height: 1600)) { phase in
                    switch phase {
                    case .success(let image):
                        image
                            .resizable()
                            .aspectRatio(contentMode: .fit)
                            .scaleEffect(scale)
                            .gesture(magnificationGesture)
                            .frame(width: geometry.size.width, height: geometry.size.height)
                    default:
                        ProgressView()
                            .frame(width: geometry.size.width, height: geometry.size.height)
                    }
                }
            }
            .background(Color.black)
            .ignoresSafeArea()
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        dismiss()
                    } label: {
                        Image(systemName: "xmark.circle.fill")
                            .font(.title2)
                            .symbolRenderingMode(.hierarchical)
                            .foregroundStyle(.white)
                    }
                }
            }
            .toolbarBackground(.hidden, for: .navigationBar)
        }
    }

    private var magnificationGesture: some Gesture {
        MagnificationGesture()
            .onChanged { value in
                let delta = value / lastScale
                lastScale = value
                scale = min(max(scale * delta, 1), 4)
            }
            .onEnded { _ in
                lastScale = 1.0
                if scale < 1 {
                    withAnimation(.spring()) {
                        scale = 1
                    }
                }
            }
    }
}

#Preview {
    NavigationStack {
        PhotoDetailView(photo: .preview)
    }
}
