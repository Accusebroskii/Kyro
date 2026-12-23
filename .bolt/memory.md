# Project memory

## Product intent & audience

- Discord bot project (Node.js) with feature modules: owner-only commands, AI commands (via OpenRouter), Fortnite lookup, music (Spotify links, YouTube playback), suggesting a hobbyist/personal-use bot rather than a commercial product.
- Single-instance deployment target; user runs it on Replit.

## Brand personality & voice

- No explicit brand identity established yet; tone so far is casual hobbyist.

## Visual design & UX direction

- No user-facing UI yet; interaction is via Discord commands. Any future dashboard/config UI should follow Discord-adjacent conventions.

## Decisions, constraints & rationale

- Secrets are loaded exclusively from environment variables (`process.env`); a `.env` file is **not** read. Required: `DISCORD_TOKEN`, `DISCORD_CLIENT_ID`. Optional: `OWNER_ID`, `OPENROUTER_API_KEY`, `OPENROUTER_MODEL`, `FORTNITE_API_KEY`, `SPOTIFY_CLIENT_ID`/`SPOTIFY_CLIENT_SECRET`, `YT_COOKIES`. Never hardcode these values or include them in files/memory.
- On Replit, secrets are managed via the Secrets panel; restart required after changes for the bot to pick them up.
- Offered (not yet accepted): adding automatic `.env` loading if the user wants file-based secrets locally.

## Open questions & assumptions

- Assumed the bot is already running from Replit; local development workflow not confirmed.
- Whether the user wants `.env` support added is unresolved.
- Command prefix/slash-command structure and full feature list not yet inventoried in memory.