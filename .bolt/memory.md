# Project memory

## Product intent & audience

- Discord bot (Node.js) with feature modules: owner-only commands, AI commands (OpenRouter), Fortnite lookup, music (Spotify links, YouTube playback). Hobbyist/personal-use, single-instance deployment.
- Full feature footprint: per-server settings (welcome, log channels, automod, verification, counting, partnerships, starboard), moderation (mod logs, warnings, reports), tickets/modmail, engagement (XP levels, role rewards, giveaways, suggestions, starboard), utility (AFK, reminders, reaction/auto roles, playlists, server backups, application forms, AI chat history).

## Brand personality & voice

- No explicit brand identity; casual hobbyist tone.

## Visual design & UX direction

- Interaction is via Discord commands; no user-facing UI yet. Any future dashboard/config UI should follow Discord-adjacent conventions.

## Decisions, constraints & rationale

- **Hosting migrated: user no longer uses Replit; the bot now runs on Bolt alongside the app.** Dev startup builds the bot and launches it with the web server; secrets come from the Bolt Secrets panel (database icon → Secrets). Earlier note that long-lived processes couldn't run in the sandbox is superseded; bots only stay online while the app runs, and published apps are the reliable 24/7 home.
- Data layer: Drizzle ORM schema (~27 tables) with built-in Supabase instance; single migration matches the code schema exactly. RLS enabled on all tables: bot uses a privileged connection; public side read-only. Tables start empty.
- Bot accepts the database setting under both naming conventions; Supabase connectivity confirmed. Dependencies install cleanly; project builds end to end.
- Secrets come exclusively from environment variables; `.env` is **not** read. Required: `DISCORD_TOKEN`, `DISCORD_CLIENT_ID`, `DATABASE_URL`. Optional: `OWNER_ID`, `OPENROUTER_API_KEY`/`OPENROUTER_MODEL`, `FORTNITE_API_KEY`, `SPOTIFY_CLIENT_ID`/`SPOTIFY_CLIENT_SECRET`, `YT_COOKIES`. Never hardcode or store these values.
- Discord Developer Portal must have Presence, Server Members, and Message Content intents enabled for the bot to start.

## Open questions & assumptions

- Secrets (`DISCORD_TOKEN`, `DISCORD_CLIENT_ID`, `DATABASE_URL`) not yet confirmed as added by the user in the Bolt Secrets panel.
- Whether the user wants `.env` support added is unresolved.
- Command prefix/slash-command structure not yet inventoried in memory.
- Backups/migration strategy beyond initial database creation not discussed.
- Pending verification: confirm data actually persists by using a data-saving command (e.g., setting a welcome channel) once the bot is running.