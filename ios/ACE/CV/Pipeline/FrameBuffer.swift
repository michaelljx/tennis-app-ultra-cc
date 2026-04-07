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

    /// Get the window AND clear the buffer so a new window must be accumulated.
    /// Use this for classification to prevent every-frame triggering.
    func consumeWindow() -> [[NormalizedKeypoint]]? {
        guard buffer.count >= capacity else {
            return nil
        }
        let window = buffer
        buffer.removeAll()
        return window
    }

    /// Return the window if full, then drop only `stride` oldest frames (sliding window).
    /// Produces overlapping windows for offline processing where every stroke must be caught.
    func slideWindow(stride: Int = 5) -> [[NormalizedKeypoint]]? {
        guard buffer.count >= capacity else { return nil }
        let window = Array(buffer)
        buffer.removeFirst(stride)
        return window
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
