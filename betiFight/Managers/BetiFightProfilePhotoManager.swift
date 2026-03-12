import Foundation
import UIKit
import SwiftUI
import Combine

final class BetiFightProfilePhotoManager: ObservableObject {
    static let shared = BetiFightProfilePhotoManager()

    private let bfProfilePhotoKey = "bf_profile_photo_v1"

    @Published var bfProfilePhoto: UIImage?

    private init() {
        bfLoadPhoto()
    }

    func bfSavePhoto(_ image: UIImage) {
        guard let bfData = image.jpegData(compressionQuality: 0.8) else { return }
        UserDefaults.standard.set(bfData, forKey: bfProfilePhotoKey)
        bfProfilePhoto = image
    }

    func bfLoadPhoto() {
        guard let bfData = UserDefaults.standard.data(forKey: bfProfilePhotoKey),
              let bfImage = UIImage(data: bfData) else {
            bfProfilePhoto = nil
            return
        }
        bfProfilePhoto = bfImage
    }

    func bfDeletePhoto() {
        UserDefaults.standard.removeObject(forKey: bfProfilePhotoKey)
        bfProfilePhoto = nil
    }
}
