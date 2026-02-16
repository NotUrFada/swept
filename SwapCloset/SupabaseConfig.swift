//
//  SupabaseConfig.swift
//  SwapCloset
//
//  Set your project URL and anon key from Supabase Dashboard → Settings → API.
//

import Foundation
import Supabase

enum SupabaseConfig {
    /// Your Supabase project URL (e.g. https://xxxx.supabase.co)
    static let url = URL(string: ProcessInfo.processInfo.environment["SUPABASE_URL"] ?? "https://spsygdkelgxntcbwbdej.supabase.co")!
    /// Project anon/public key (safe to use in the app)
    static let anonKey = ProcessInfo.processInfo.environment["SUPABASE_ANON_KEY"] ?? "eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6InNwc3lnZGtlbGd4bnRjYndiZGVqIiwicm9sZSI6ImFub24iLCJpYXQiOjE3NzEyMDAxOTAsImV4cCI6MjA4Njc3NjE5MH0.wzCyhB0zSkpWl3uYJff1SY9wmKh3yWFJstCikkg_DdU"

    static let client: SupabaseClient = {
        SupabaseClient(supabaseURL: url, supabaseKey: anonKey)
    }()
}
