# Nexus

A dark-mode, school-scoped social graph app for iOS: each user sees the people at their school as an interactive node graph and sends or accepts connection requests.

Status: MVP prototype. The UI runs fully in a local demo mode; the Supabase-backed path needs your own Supabase project. No backend credentials are included in this repository.

## Stack

- SwiftUI, iOS 26 deployment target
- Observation (`@Observable`) MVVM
- SpriteKit for the graph renderer
- Supabase (Auth, PostgreSQL, Realtime) through `supabase-swift` 2.x, added as a Swift Package in the Xcode project
- XCTest unit tests and XCUITest UI tests

## How it works

- `Nexus/App`: app lifecycle, routing, tab shell
- `Nexus/Core`: theme, models, services, stores, utilities. `Core/Supabase` holds the client provider, config, and error mapping. `Core/State/DemoDataFactory.swift` supplies mock data for demo mode.
- `Nexus/Auth`: sign-in and profile onboarding
- `Nexus/Graph`: layout engine, SpriteKit scene, node and edge factories, graph screen
- `Nexus/Connections`: pending requests and user search
- `Nexus/Profile`: profile sheet and connect state
- `Supabase/`: SQL schema (`profiles`, `connections`), row-level security policies, optional seed data

Row-level security restricts profile reads to users at the same school, lets users insert and update only their own profile, lets only the requester create a connection, lets only the addressee accept it, and lets either participant read or delete it. `RealtimeConnectionsService` subscribes to connection changes.

## Run it

### UI-only demo mode

1. Open `Nexus.xcodeproj` in Xcode and let it resolve packages.
2. Build and run on a simulator or device.
3. On the auth screen, tap **Bypass Sign-In**. Demo mode loads mock graph and connection data and makes no Supabase calls.

### With Supabase

1. Create a Supabase project.
2. Run `Supabase/schema.sql`, then `Supabase/policies.sql` (and optionally `Supabase/seed.sql`).
3. Enable Email auth in the Supabase Authentication settings.
4. Replace the placeholders in `Nexus/Core/Supabase/SupabaseConfig.swift` with your project URL and anon key. Do not commit real keys.
5. Build and run.

## Tests

`NexusTests` covers view models, services, the graph layout engine, and mutual-connection logic. `NexusUITests` covers the auth, connections, and graph interaction flows. Run both from the `Nexus` scheme in Xcode (Product > Test).

## Limitations

- Credentials are compile-time constants in `SupabaseConfig.swift`; there is no per-environment configuration.
- Not tested against a production Supabase project or with real users.
