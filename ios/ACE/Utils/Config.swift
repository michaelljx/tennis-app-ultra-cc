import Foundation

// ============================================================
// App Configuration — ACE Tennis App
// Environment-based config for Supabase + Mock mode
// ============================================================

enum AppConfig {
    /// Supabase project URL
    static let supabaseURL: String = {
        if let url = ProcessInfo.processInfo.environment["SUPABASE_URL"], !url.isEmpty {
            return url
        }
        // Fallback for development — replace with your project URL
        return "https://your-project.supabase.co"
    }()

    /// Supabase anonymous key
    static let supabaseAnonKey: String = {
        if let key = ProcessInfo.processInfo.environment["SUPABASE_ANON_KEY"], !key.isEmpty {
            return key
        }
        // Fallback for development — replace with your anon key
        return "your-anon-key"
    }()

    /// When true, use mock data instead of Supabase. Defaults to true.
    static let useMock: Bool = {
        if let value = ProcessInfo.processInfo.environment["USE_MOCK"] {
            return value != "false"
        }
        return true
    }()
}
