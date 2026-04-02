import AVFoundation

enum CameraPermission {
    static var isGranted: Bool {
        AVCaptureDevice.authorizationStatus(for: .video) == .authorized
    }

    static var isDenied: Bool {
        AVCaptureDevice.authorizationStatus(for: .video) == .denied
    }

    static func request() async -> Bool {
        await AVCaptureDevice.requestAccess(for: .video)
    }
}
