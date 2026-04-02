import Foundation

// ============================================================
// FrameBuffer — ACE Tennis App (iOS)
// Thread-safe ring buffer for 20-frame temporal window
// ============================================================

actor FrameBuffer {
    private var buffer: [[NormalizedKeypoint]] = []
    private let capacity: Int

    init(capacity: Int = 20) {
        self.capacity = capacity
    }

    /// Append a frame to the buffer. If capacity is exceeded, oldest frame is dropped.
    func append(_ keypoints: [NormalizedKeypoint]) {
        buffer.append(keypoints)
        if buffer.count > capacity {
            buffer.removeFirst()
        }
    }

    /// Get the full temporal window. Returns nil if buffer hasn't reached capacity yet.
    func getWindow() -> [[NormalizedKeypoint]]? {
        guard buffer.count >= capacity else {
            return nil
        }
        return buffer
    }

    /// Clear all frames
    func clear() {
        buffer.removeAll()
    }

    /// Current frame count
    var count: Int {
        buffer.count
    }

    /// Check if buffer is full
    var isFull: Bool {
        buffer.count >= capacity
    }
}
