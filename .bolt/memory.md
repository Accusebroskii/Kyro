# Project memory

## Product intent & audience

- Discord bot (Node.js) with feature modules: owner-only commands, AI commands (OpenRouter), Fortnite lookup, music (Spotify links, YouTube playback). Hobbyist/personal-use, single-instance deployment on Replit.
- Full feature footprint: per-server settings (welcome, log channels, automod, verification, counting, partnerships, starboard), moderation (mod logs, warnings, reports), tickets/modmail, engagement (XP levels, role rewards, giveaways, suggestions, starboard), utility (AFK, reminders, reaction/auto roles, playlists, server backups, application forms, AI chat history).

## Brand personality & voice

- No explicit brand identity; casual hobbyist tone.

## Visual design & UX direction

- Interaction is via Discord commands; no user-facing UI yet. Any future dashboard/config UI should follow Discord-adjacent conventions.

## Decisions, constraints & rationale

- Data layer: Drizzle ORM schema (~27 tables) with built-in Supabase instance; single migration matches the code schema exactly. RLS enabled on all tables: bot uses a privileged connection; public side read-only. Tables start empty.
- Bot now accepts the database setting under both naming conventions (project provides it under a name the bot originally didn't expect); Supabase connectivity confirmed.
- Dependencies now install cleanly (fixed missing Python needed by music feature); project builds end to end.
- This sandbox cannot run long-lived processes; running the bot must happen on Replit.
- Secrets come exclusively from environment variables (`process.env`); `.env` is **not** read. Required: `DISCORD_TOKEN`, `DISCORD_CLIENT_ID`, `DATABASE_URL`. Optional: `OWNER_ID`, `OPENROUTER_API_KEY`/`OPENROUTER_MODEL`, `FORTNITE_API_KEY`, `SPOTIFY_CLIENT_ID`/`SPOTIFY_CLIENT_SECRET`, `YT_COOKIES`. Never hardcode or store these values.
- On Replit, secrets are managed via the Secrets panel; restart required after changes.

## Open questions & assumptions

- Local development workflow not confirmed; assumed bot runs from Replit (press Run to start).
- Whether the user wants `.env` support added is unresolved.
- Command prefix/slash-command structure not yet inventoried in memory.
- Backups/migration strategy beyond initial database creation not discussed.
- Pending verification: confirm data actually persists by using a data-saving command (e.g., setting a welcome channel) once the bot is running.