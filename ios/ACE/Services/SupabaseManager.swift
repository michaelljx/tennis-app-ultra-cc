import Foundation
import Supabase

// ============================================================
// Supabase Client Manager — ACE Tennis App
// Mirrors lib/supabase/client.ts
// ============================================================

@MainActor
final class SupabaseManager {
    static let shared = SupabaseManager()

    let client: SupabaseClient

    private init() {
        client = SupabaseClient(
            supabaseURL: URL(string: AppConfig.supabaseURL)!,
            supabaseKey: AppConfig.supabaseAnonKey
        )

        if !AppConfig.useMock {
            print("[ACE] Supabase initialized: \(AppConfig.supabaseURL)")
        } else {
            print("[ACE] Running in Mock mode — Supabase client created but unused")
        }
    }
}
