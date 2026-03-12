import SwiftUI
import UIKit
import AVFoundation
import Photos

struct BetiFightImagePicker: UIViewControllerRepresentable {
    @Environment(\.dismiss) private var dismiss
    let bfSourceType: UIImagePickerController.SourceType
    let bfOnPick: (UIImage) -> Void

    func makeUIViewController(context: Context) -> UIImagePickerController {
        let bfPicker = UIImagePickerController()
        bfPicker.sourceType = bfSourceType
        bfPicker.allowsEditing = true
        bfPicker.delegate = context.coordinator
        return bfPicker
    }

    func updateUIViewController(_ uiViewController: UIImagePickerController, context: Context) {}

    func makeCoordinator() -> BetiFightImagePickerCoordinator {
        BetiFightImagePickerCoordinator(dismiss: dismiss, onPick: bfOnPick)
    }
}

final class BetiFightImagePickerCoordinator: NSObject, UIImagePickerControllerDelegate, UINavigationControllerDelegate {
    let dismiss: DismissAction
    let onPick: (UIImage) -> Void

    init(dismiss: DismissAction, onPick: @escaping (UIImage) -> Void) {
        self.dismiss = dismiss
        self.onPick = onPick
    }

    func imagePickerController(_ picker: UIImagePickerController, didFinishPickingMediaWithInfo info: [UIImagePickerController.InfoKey: Any]) {
        if let bfImage = info[.editedImage] as? UIImage ?? info[.originalImage] as? UIImage {
            onPick(bfImage)
        }
        dismiss()
    }

    func imagePickerControllerDidCancel(_ picker: UIImagePickerController) {
        dismiss()
    }
}

enum BetiFightPhotoPermission {
    static func bfRequestCameraAccess(completion: @escaping (Bool) -> Void) {
        switch AVCaptureDevice.authorizationStatus(for: .video) {
        case .authorized:
            completion(true)
        case .notDetermined:
            AVCaptureDevice.requestAccess(for: .video) { completion($0) }
        default:
            completion(false)
        }
    }

    static func bfRequestPhotoLibraryAccess(completion: @escaping (Bool) -> Void) {
        let bfStatus = PHPhotoLibrary.authorizationStatus(for: .readWrite)
        switch bfStatus {
        case .authorized, .limited:
            completion(true)
        case .notDetermined:
            PHPhotoLibrary.requestAuthorization(for: .readWrite) { status in
                DispatchQueue.main.async {
                    completion(status == .authorized || status == .limited)
                }
            }
        default:
            completion(false)
        }
    }
}
