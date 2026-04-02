import Foundation

// ============================================================
// CV Types — ACE Tennis App (iOS)
// Computer Vision pipeline type definitions
// ============================================================

// MARK: - Stroke Type

enum StrokeType: String, Codable, CaseIterable {
    case forehand = "forehand"
    case backhand = "backhand"
    case serve = "serve"
    case volley = "volley"
    case invalid = "invalid"
}

// MARK: - Normalized Keypoint

struct NormalizedKeypoint: Codable, Equatable {
    let joint: String
    let x: Float
    let y: Float
    let confidence: Float
}

// MARK: - Classification Result

struct ClassificationResult: Codable {
    let strokeType: StrokeType
    let confidence: Float
    let allProbabilities: [StrokeType: Float]
}

// MARK: - Stroke Event

struct StrokeEvent: Identifiable, Codable {
    let id: UUID
    let strokeType: StrokeType
    let confidence: Float
    let timestamp: Date
    let skeletonData: [NormalizedKeypoint]?

    init(id: UUID = UUID(), strokeType: StrokeType, confidence: Float, timestamp: Date = Date(), skeletonData: [NormalizedKeypoint]? = nil) {
        self.id = id
        self.strokeType = strokeType
        self.confidence = confidence
        self.timestamp = timestamp
        self.skeletonData = skeletonData
    }
}

// MARK: - CV Session Config

struct CVSessionConfig: Codable {
    let mode: String  // RecordingMode.rawValue
    let modelVersion: String
    let userId: String
}

// MARK: - CV Session State

enum CVSessionState: String, Codable {
    case idle
    case recording
    case processing
    case paused
}

// MARK: - CV Pipeline Error

enum CVPipelineError: Error, LocalizedError {
    case cameraUnavailable
    case cameraPermissionDenied
    case skeletonExtractionFailed
    case classificationFailed(String)
    case persistenceFailed(String)
    case invalidConfiguration

    var errorDescription: String? {
        switch self {
        case .cameraUnavailable:
            return "Camera is unavailable"
        case .cameraPermissionDenied:
            return "Camera permission denied"
        case .skeletonExtractionFailed:
            return "Failed to extract skeleton"
        case .classificationFailed(let reason):
            return "Classification failed: \(reason)"
        case .persistenceFailed(let reason):
            return "Persistence failed: \(reason)"
        case .invalidConfiguration:
            return "Invalid configuration"
        }
    }
}

// MARK: - Handedness

enum Handedness: String, Codable, CaseIterable {
    case right = "right"
    case left = "left"
}

// MARK: - Player CV Profile

struct PlayerCVProfile: Codable {
    let userId: String
    var handedness: Handedness
    var isCalibrated: Bool
    var calibrationStrokes: Int
    var mamlModelVersion: String?
    var lastCalibrationAt: Date?
}

// MARK: - Calibration Progress

struct CalibrationProgress: Codable {
    var completedStrokes: Int
    let requiredStrokes: Int  // 40
    var perTypeCount: [StrokeType: Int]

    var isComplete: Bool {
        completedStrokes >= requiredStrokes
    }

    var progressFraction: Double {
        Double(completedStrokes) / Double(requiredStrokes)
    }
}

// MARK: - Session Summary

struct SessionSummary: Codable, Identifiable {
    var id: UUID { sessionId }
    let sessionId: UUID
    let duration: TimeInterval
    let totalStrokes: Int
    let strokeBreakdown: [StrokeType: Int]
    let averageConfidence: Float
    let modelVersion: String
}

// MARK: - Notification Names

extension Notification.Name {
    /// Posted after any CV session is saved (recording or upload). Views subscribe to refresh data.
    static let cvSessionDidUpdate = Notification.Name("com.ace.cvSessionDidUpdate")
}
