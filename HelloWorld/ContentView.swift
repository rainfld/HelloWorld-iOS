import SwiftUI
import PhotosUI

struct ContentView: View {
    @State private var viewModel = ContentViewModel()

    var body: some View {
        ZStack {
            viewModel.backgroundColor
                .ignoresSafeArea()
                .animation(.easeInOut(duration: 0.4), value: viewModel.backgroundColor)

            ScrollView {
                VStack(spacing: 24) {
                    Text("Hello, World!")
                        .font(.largeTitle.bold())
                        .padding(.top, 8)

                    // ── Buttons ──────────────────────────────────────────
                    HStack(spacing: 12) {
                        Button {
                            viewModel.cycleBackgroundColor()
                        } label: {
                            Label("Change Color", systemImage: "paintpalette.fill")
                                .font(.headline)
                                .padding(.horizontal, 20)
                                .padding(.vertical, 12)
                                .background(.ultraThinMaterial, in: Capsule())
                        }

                        PhotosPicker(
                            selection: $viewModel.photoItem,
                            matching: .images
                        ) {
                            Label("Choose Photo", systemImage: "photo.on.rectangle.angled")
                                .font(.headline)
                                .padding(.horizontal, 20)
                                .padding(.vertical, 12)
                                .background(.ultraThinMaterial, in: Capsule())
                        }
                    }

                    // ── Selected photo ───────────────────────────────────
                    if let image = viewModel.selectedImage {
                        Image(uiImage: image)
                            .resizable()
                            .scaledToFit()
                            .clipShape(RoundedRectangle(cornerRadius: 16))
                            .shadow(radius: 8)
                            .padding(.horizontal)
                            .transition(.scale.combined(with: .opacity))
                    }

                    // ── Description ──────────────────────────────────────
                    Group {
                        if viewModel.isLoadingDescription {
                            HStack(spacing: 8) {
                                ProgressView()
                                Text("Describing image…")
                                    .font(.subheadline)
                                    .foregroundStyle(.secondary)
                            }
                        } else if !viewModel.imageDescription.isEmpty {
                            Text(viewModel.imageDescription)
                                .font(.body)
                                .multilineTextAlignment(.center)
                                .padding(.horizontal)
                                .transition(.opacity)
                        } else if let error = viewModel.descriptionError {
                            Label(error, systemImage: "exclamationmark.triangle.fill")
                                .font(.caption)
                                .foregroundStyle(.red)
                                .padding(.horizontal)
                        }
                    }
                    .animation(.easeInOut, value: viewModel.isLoadingDescription)
                    .animation(.easeInOut, value: viewModel.imageDescription)
                }
                .padding(.vertical, 32)
            }
        }
        .onChange(of: viewModel.photoItem) { _, newItem in
            guard let newItem else { return }
            Task { await viewModel.loadImage(from: newItem) }
        }
    }
}


#Preview {
    ContentView()
}
