# Project memory

## Product intent & audience

- Discord bot (Node.js) with feature modules: owner-only commands, AI commands (OpenRouter), Fortnite lookup, music (Spotify links, YouTube playback). Hobbyist/personal-use, single-instance deployment on Replit.
- Full feature footprint now clearer: per-server settings (welcome, log channels, automod, verification, counting, partnerships, starboard), moderation (mod logs, warnings, reports), tickets/modmail, engagement (XP levels, role rewards, giveaways, suggestions, starboard), utility (AFK, reminders, reaction/auto roles, playlists, server backups, application forms, AI chat history).

## Brand personality & voice

- No explicit brand identity; casual hobbyist tone.

## Visual design & UX direction

- Interaction is via Discord commands; no user-facing UI yet. Any future dashboard/config UI should follow Discord-adjacent conventions.

## Decisions, constraints & rationale

- Data layer: Drizzle ORM schema defined in code (~27 tables); database instantiated via built-in Supabase instance using a single migration matching the code schema exactly.
- Row-level security enabled on all tables: bot uses a privileged connection with full access; public-facing side is read-only. Tables start empty and populate through bot usage.
- No project code changes were needed for the database — bot picks it up automatically on next run.
- Secrets are loaded exclusively from environment variables (`process.env`); `.env` is **not** read. Required: `DISCORD_TOKEN`, `DISCORD_CLIENT_ID`. Optional: `OWNER_ID`, `OPENROUTER_API_KEY`, `OPENROUTER_MODEL`, `FORTNITE_API_KEY`, `SPOTIFY_CLIENT_ID`/`SPOTIFY_CLIENT_SECRET`, `YT_COOKIES`. Never hardcode or store these values.
- On Replit, secrets are managed via the Secrets panel; restart required after changes. Bot must be restarted to use the new database.

## Open questions & assumptions

- Assumed bot is already running from Replit; local development workflow not confirmed.
- Whether the user wants `.env` support added is unresolved.
- Command prefix/slash-command structure not yet inventoried in memory.
- Backups/migration strategy for the new database beyond initial creation not discussed.