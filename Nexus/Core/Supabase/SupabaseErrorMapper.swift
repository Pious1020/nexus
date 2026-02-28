import Foundation

enum SupabaseErrorMapper {
    static func message(for error: Error) -> String {
        let description = String(describing: error).lowercased()

        if description.contains("invalid login") || description.contains("invalid credentials") {
            return "Invalid email or password."
        }
        if description.contains("email not confirmed") {
            return "Please verify your email address before continuing."
        }
        if description.contains("network") || description.contains("offline") {
            return "Network unavailable. Check your connection and retry."
        }
        if description.contains("duplicate") || description.contains("unique") {
            return "That request already exists."
        }

        return "Something went wrong. Please try again."
    }
}
