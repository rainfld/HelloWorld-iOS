import SwiftUI
import PhotosUI

@Observable
@MainActor
final class ContentViewModel {

    // MARK: - Background color state

    var backgroundColor: Color = .white

    private let colors: [Color] = [.white, .mint, .indigo, .orange, .pink, .yellow, .teal]
    private var colorIndex = 0

    func cycleBackgroundColor() {
        colorIndex = (colorIndex + 1) % colors.count
        backgroundColor = colors[colorIndex]
    }

    // MARK: - Photo picker state

    var photoItem: PhotosPickerItem?
    var selectedImage: UIImage?

    // MARK: - Description state

    var imageDescription: String = ""
    var isLoadingDescription = false
    var descriptionError: String?

    // MARK: - Photo loading + description

    func loadImage(from item: PhotosPickerItem) async {
        selectedImage = nil
        imageDescription = ""
        descriptionError = nil

        guard let data = try? await item.loadTransferable(type: Data.self),
              let image = UIImage(data: data) else { return }

        selectedImage = image
        isLoadingDescription = true
        defer { isLoadingDescription = false }

        do {
            imageDescription = try await ClaudeAPIClient.describeImage(image)
        } catch {
            descriptionError = error.localizedDescription
        }
    }
}
