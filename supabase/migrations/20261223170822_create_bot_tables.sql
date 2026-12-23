/*
# Create Calyx Discord bot tables

1. Purpose
This migration creates the full database schema used by the Calyx Discord bot.
The bot previously defined these tables in code but the hosted database was empty,
so none of its features (moderation, tickets, levels, giveaways, etc.) could store data.

2. New Tables (all columns match the bot's existing code definitions)
- `guild_config` — one settings row per Discord server (welcome messages, log channels,
  automod toggles, verification, counting, suggestions, partnerships, starboard, etc.)
- `mod_logs` — moderation actions (ban/kick/mute history per server)
- `warnings` — user warnings with active flag
- `tickets`, `ticket_topics`, `ticket_panels` — support ticket system, panel topics and panels
- `modmail_threads` — modmail conversations between members and staff
- `reports` — user/server reports with status and assignment
- `auto_roles` — roles automatically given on join
- `music_playlists`, `music_playlist_songs` — saved playlists and their tracks
- `afk_status` — per-user AFK reasons
- `server_backups` — JSON snapshots of server settings
- `reaction_roles` — emoji-to-role mappings on messages
- `user_levels`, `level_role_rewards` — XP/leveling and level-based role rewards
- `panel_drafts` — in-progress control panel sessions
- `giveaways`, `giveaway_entries` — giveaways and their entrants
- `reminders` — scheduled user reminders
- `starboard_posts` — messages promoted to the starboard
- `suggestions` — user suggestions
- `ai_user_settings`, `ai_messages` — per-user AI preferences and chat history
- `setup_access_roles` — roles allowed to run server setup commands
- `application_forms`, `application_submissions` — application forms and member submissions

3. Indexes
- Indexes on `guild_id` (and other frequent lookup columns) for fast per-server queries.
- Unique constraints as required by the bot: guild_config.guild_id, starboard_posts.message_id,
  panel_drafts.session_id, setup_access_roles(guild_id, role_id).

4. Security
- Row Level Security enabled on every table.
- The bot itself connects with a privileged (admin) role that bypasses RLS, so its
  reads/writes are unaffected.
- Public Data API access is intentionally read-only: SELECT granted to `anon` and
  `authenticated` with a USING (true) policy, because this is shared Discord bot data
  with no per-user ownership. Writes are NOT granted to anon/authenticated — all writes
  go through the bot's privileged connection.
- Full CRUD granted to `service_role` (including sequence USAGE for the serial id columns)
  so any server-side function can read and write these tables.
*/

-- ============ guild_config ============
CREATE TABLE IF NOT EXISTS guild_config (
  id serial PRIMARY KEY,
  guild_id text NOT NULL UNIQUE,
  guild_name text NOT NULL DEFAULT 'Unknown Guild',
  guild_icon_url text,
  member_count integer DEFAULT 0,
  welcome_channel_id text,
  welcome_message text,
  welcome_background_url text,
  welcome_accent_color text NOT NULL DEFAULT '#9b59b6',
  welcome_show_avatar boolean NOT NULL DEFAULT true,
  welcome_show_server_icon boolean NOT NULL DEFAULT true,
  welcome_show_member_count boolean NOT NULL DEFAULT true,
  log_channel_id text,
  mod_log_channel_id text,
  ticket_category_id text,
  ticket_log_channel_id text,
  ticket_counter integer NOT NULL DEFAULT 0,
  modmail_forum_id text,
  mute_role_id text,
  mod_role_id text,
  admin_role_id text,
  owner_id text,
  antispam_enabled boolean NOT NULL DEFAULT false,
  anti_raid_enabled boolean NOT NULL DEFAULT false,
  automod_enabled boolean NOT NULL DEFAULT false,
  join_to_create_channel_id text,
  join_to_create_category_id text,
  max_warnings integer NOT NULL DEFAULT 3,
  verification_enabled boolean NOT NULL DEFAULT false,
  verification_method text,
  verification_channel_id text,
  verification_message_id text,
  unverified_role_id text,
  verified_role_id text,
  verification_word text,
  counting_channel_id text,
  counting_current integer NOT NULL DEFAULT 0,
  counting_high_score integer NOT NULL DEFAULT 0,
  counting_last_user_id text,
  suggestions_channel_id text,
  partnership_channel_id text,
  partnership_review_channel_id text,
  partnership_ticket_category_id text,
  partnership_ad text,
  partnership_role_id text,
  partnership_panel_channel_id text,
  partnership_panel_message_id text,
  starboard_channel_id text,
  starboard_threshold integer NOT NULL DEFAULT 3,
  created_at timestamptz NOT NULL DEFAULT now(),
  updated_at timestamptz NOT NULL DEFAULT now()
);

-- ============ moderation ============
CREATE TABLE IF NOT EXISTS mod_logs (
  id serial PRIMARY KEY,
  guild_id text NOT NULL,
  action text NOT NULL,
  target_id text NOT NULL,
  target_tag text NOT NULL,
  moderator_id text NOT NULL,
  moderator_tag text NOT NULL,
  reason text,
  duration text,
  created_at timestamptz NOT NULL DEFAULT now()
);

CREATE TABLE IF NOT EXISTS warnings (
  id serial PRIMARY KEY,
  guild_id text NOT NULL,
  user_id text NOT NULL,
  user_tag text NOT NULL,
  moderator_id text NOT NULL,
  moderator_tag text NOT NULL,
  reason text NOT NULL,
  active boolean NOT NULL DEFAULT true,
  created_at timestamptz NOT NULL DEFAULT now()
);

CREATE TABLE IF NOT EXISTS reports (
  id serial PRIMARY KEY,
  guild_id text NOT NULL,
  type text NOT NULL,
  user_id text NOT NULL,
  user_tag text NOT NULL,
  title text NOT NULL,
  description text NOT NULL,
  reported_user_id text,
  reported_user_tag text,
  server_name text,
  priority text NOT NULL DEFAULT 'medium',
  status text NOT NULL DEFAULT 'open',
  assigned_to text,
  resolution text,
  created_at timestamptz NOT NULL DEFAULT now(),
  updated_at timestamptz NOT NULL DEFAULT now()
);

-- ============ tickets ============
CREATE TABLE IF NOT EXISTS tickets (
  id serial PRIMARY KEY,
  guild_id text NOT NULL,
  ticket_number integer NOT NULL,
  user_id text NOT NULL,
  user_tag text NOT NULL,
  subject text,
  channel_id text,
  status text NOT NULL DEFAULT 'open',
  claimed_by text,
  claimed_by_tag text,
  closed_by text,
  closed_reason text,
  partnership_application_data jsonb,
  partnership_post_message_id text,
  created_at timestamptz NOT NULL DEFAULT now(),
  closed_at timestamptz
);

CREATE TABLE IF NOT EXISTS ticket_topics (
  id serial PRIMARY KEY,
  guild_id text NOT NULL,
  panel_name text NOT NULL DEFAULT 'default',
  label text NOT NULL,
  description text,
  emoji text DEFAULT '📩',
  created_at timestamptz NOT NULL DEFAULT now()
);

CREATE TABLE IF NOT EXISTS ticket_panels (
  id serial PRIMARY KEY,
  guild_id text NOT NULL,
  panel_name text NOT NULL,
  title text NOT NULL,
  description text,
  channel_id text,
  created_at timestamptz NOT NULL DEFAULT now()
);

-- ============ modmail ============
CREATE TABLE IF NOT EXISTS modmail_threads (
  id serial PRIMARY KEY,
  guild_id text NOT NULL,
  user_id text NOT NULL,
  user_tag text NOT NULL,
  subject text,
  thread_channel_id text,
  status text NOT NULL DEFAULT 'open',
  closed_by text,
  closed_reason text,
  created_at timestamptz NOT NULL DEFAULT now(),
  closed_at timestamptz
);

-- ============ roles ============
CREATE TABLE IF NOT EXISTS auto_roles (
  id serial PRIMARY KEY,
  guild_id text NOT NULL,
  role_id text NOT NULL,
  role_name text NOT NULL,
  created_at timestamptz NOT NULL DEFAULT now()
);

CREATE TABLE IF NOT EXISTS reaction_roles (
  id serial PRIMARY KEY,
  guild_id text NOT NULL,
  channel_id text NOT NULL,
  message_id text NOT NULL,
  emoji_key text NOT NULL,
  emoji_display text NOT NULL,
  role_id text NOT NULL,
  created_at timestamptz NOT NULL DEFAULT now()
);

CREATE TABLE IF NOT EXISTS level_role_rewards (
  id serial PRIMARY KEY,
  guild_id text NOT NULL,
  level integer NOT NULL,
  role_id text NOT NULL
);

CREATE TABLE IF NOT EXISTS setup_access_roles (
  id serial PRIMARY KEY,
  guild_id text NOT NULL,
  role_id text NOT NULL,
  created_by text NOT NULL,
  created_at timestamptz NOT NULL DEFAULT now(),
  CONSTRAINT setup_access_roles_guild_role_unique UNIQUE (guild_id, role_id)
);

-- ============ music ============
CREATE TABLE IF NOT EXISTS music_playlists (
  id serial PRIMARY KEY,
  guild_id text NOT NULL,
  name text NOT NULL,
  created_by text NOT NULL,
  created_by_tag text NOT NULL,
  created_at timestamptz NOT NULL DEFAULT now()
);

CREATE TABLE IF NOT EXISTS music_playlist_songs (
  id serial PRIMARY KEY,
  playlist_id integer NOT NULL,
  title text NOT NULL,
  url text NOT NULL,
  duration text NOT NULL,
  thumbnail text NOT NULL DEFAULT '',
  added_at timestamptz NOT NULL DEFAULT now()
);

-- ============ utility ============
CREATE TABLE IF NOT EXISTS afk_status (
  id serial PRIMARY KEY,
  guild_id text NOT NULL,
  user_id text NOT NULL,
  reason text NOT NULL,
  created_at timestamptz NOT NULL DEFAULT now()
);

CREATE TABLE IF NOT EXISTS reminders (
  id serial PRIMARY KEY,
  guild_id text NOT NULL,
  user_id text NOT NULL,
  channel_id text NOT NULL,
  message text NOT NULL,
  remind_at timestamptz NOT NULL,
  delivered boolean NOT NULL DEFAULT false,
  created_at timestamptz NOT NULL DEFAULT now()
);

CREATE TABLE IF NOT EXISTS user_levels (
  id serial PRIMARY KEY,
  guild_id text NOT NULL,
  user_id text NOT NULL,
  xp integer NOT NULL DEFAULT 0,
  level integer NOT NULL DEFAULT 0,
  last_message_at timestamptz
);

CREATE TABLE IF NOT EXISTS server_backups (
  id serial PRIMARY KEY,
  guild_id text NOT NULL,
  created_by text NOT NULL,
  data jsonb NOT NULL,
  created_at timestamptz NOT NULL DEFAULT now()
);

CREATE TABLE IF NOT EXISTS panel_drafts (
  id serial PRIMARY KEY,
  session_id text NOT NULL UNIQUE,
  guild_id text NOT NULL,
  user_id text NOT NULL,
  data jsonb NOT NULL,
  updated_at timestamptz NOT NULL DEFAULT now()
);

CREATE TABLE IF NOT EXISTS starboard_posts (
  id serial PRIMARY KEY,
  guild_id text NOT NULL,
  message_id text NOT NULL UNIQUE,
  starboard_message_id text NOT NULL,
  star_count integer NOT NULL DEFAULT 0,
  created_at timestamptz NOT NULL DEFAULT now()
);

CREATE TABLE IF NOT EXISTS suggestions (
  id serial PRIMARY KEY,
  guild_id text NOT NULL,
  user_id text NOT NULL,
  user_tag text NOT NULL,
  content text NOT NULL,
  message_id text,
  created_at timestamptz NOT NULL DEFAULT now()
);

-- ============ giveaways ============
CREATE TABLE IF NOT EXISTS giveaways (
  id serial PRIMARY KEY,
  guild_id text NOT NULL,
  channel_id text NOT NULL,
  message_id text,
  prize text NOT NULL,
  winners_count integer NOT NULL DEFAULT 1,
  hosted_by text NOT NULL,
  ends_at timestamptz NOT NULL,
  ended boolean NOT NULL DEFAULT false,
  winner_ids text[],
  created_at timestamptz NOT NULL DEFAULT now()
);

CREATE TABLE IF NOT EXISTS giveaway_entries (
  id serial PRIMARY KEY,
  giveaway_id integer NOT NULL,
  user_id text NOT NULL,
  entered_at timestamptz NOT NULL DEFAULT now()
);

-- ============ ai ============
CREATE TABLE IF NOT EXISTS ai_user_settings (
  user_id text PRIMARY KEY,
  enabled boolean NOT NULL DEFAULT true,
  mode text NOT NULL DEFAULT 'calm',
  total_requests integer NOT NULL DEFAULT 0,
  created_at timestamptz NOT NULL DEFAULT now(),
  updated_at timestamptz NOT NULL DEFAULT now()
);

CREATE TABLE IF NOT EXISTS ai_messages (
  id serial PRIMARY KEY,
  user_id text NOT NULL,
  scope_id text NOT NULL,
  role text NOT NULL,
  content text NOT NULL,
  created_at timestamptz NOT NULL DEFAULT now()
);

-- ============ applications ============
CREATE TABLE IF NOT EXISTS application_forms (
  id serial PRIMARY KEY,
  guild_id text NOT NULL,
  title text NOT NULL,
  description text NOT NULL,
  panel_channel_id text NOT NULL,
  review_channel_id text NOT NULL,
  questions jsonb NOT NULL,
  active boolean NOT NULL DEFAULT true,
  created_by text NOT NULL,
  panel_message_id text,
  created_at timestamptz NOT NULL DEFAULT now()
);

CREATE TABLE IF NOT EXISTS application_submissions (
  id serial PRIMARY KEY,
  form_id integer NOT NULL,
  guild_id text NOT NULL,
  user_id text NOT NULL,
  user_tag text NOT NULL,
  answers jsonb NOT NULL,
  status text NOT NULL DEFAULT 'pending',
  review_message_id text,
  submitted_at timestamptz NOT NULL DEFAULT now()
);

-- ============ indexes ============
CREATE INDEX IF NOT EXISTS mod_logs_guild_idx ON mod_logs (guild_id);
CREATE INDEX IF NOT EXISTS warnings_guild_user_idx ON warnings (guild_id, user_id);
CREATE INDEX IF NOT EXISTS reports_guild_idx ON reports (guild_id);
CREATE INDEX IF NOT EXISTS tickets_guild_idx ON tickets (guild_id);
CREATE INDEX IF NOT EXISTS ticket_topics_guild_panel_idx ON ticket_topics (guild_id, panel_name);
CREATE INDEX IF NOT EXISTS ticket_panels_guild_idx ON ticket_panels (guild_id);
CREATE INDEX IF NOT EXISTS modmail_threads_guild_idx ON modmail_threads (guild_id);
CREATE INDEX IF NOT EXISTS auto_roles_guild_idx ON auto_roles (guild_id);
CREATE INDEX IF NOT EXISTS reaction_roles_guild_msg_idx ON reaction_roles (guild_id, message_id);
CREATE INDEX IF NOT EXISTS level_role_rewards_guild_level_idx ON level_role_rewards (guild_id, level);
CREATE INDEX IF NOT EXISTS setup_access_roles_guild_idx ON setup_access_roles (guild_id);
CREATE INDEX IF NOT EXISTS music_playlists_guild_idx ON music_playlists (guild_id);
CREATE INDEX IF NOT EXISTS music_playlist_songs_playlist_idx ON music_playlist_songs (playlist_id);
CREATE INDEX IF NOT EXISTS afk_status_guild_user_idx ON afk_status (guild_id, user_id);
CREATE INDEX IF NOT EXISTS reminders_due_idx ON reminders (remind_at) WHERE delivered = false;
CREATE INDEX IF NOT EXISTS user_levels_guild_user_idx ON user_levels (guild_id, user_id);
CREATE INDEX IF NOT EXISTS server_backups_guild_idx ON server_backups (guild_id);
CREATE INDEX IF NOT EXISTS panel_drafts_guild_idx ON panel_drafts (guild_id);
CREATE INDEX IF NOT EXISTS starboard_posts_guild_idx ON starboard_posts (guild_id);
CREATE INDEX IF NOT EXISTS suggestions_guild_idx ON suggestions (guild_id);
CREATE INDEX IF NOT EXISTS giveaways_guild_idx ON giveaways (guild_id);
CREATE INDEX IF NOT EXISTS giveaway_entries_giveaway_idx ON giveaway_entries (giveaway_id);
CREATE INDEX IF NOT EXISTS ai_messages_user_scope_id_idx ON ai_messages (user_id, scope_id, id);
CREATE INDEX IF NOT EXISTS application_forms_guild_idx ON application_forms (guild_id, id);
CREATE INDEX IF NOT EXISTS application_submissions_form_idx ON application_submissions (form_id, id);
CREATE INDEX IF NOT EXISTS application_submissions_applicant_idx ON application_submissions (guild_id, user_id);

-- ============ row level security ============
ALTER TABLE guild_config ENABLE ROW LEVEL SECURITY;
ALTER TABLE mod_logs ENABLE ROW LEVEL SECURITY;
ALTER TABLE warnings ENABLE ROW LEVEL SECURITY;
ALTER TABLE reports ENABLE ROW LEVEL SECURITY;
ALTER TABLE tickets ENABLE ROW LEVEL SECURITY;
ALTER TABLE ticket_topics ENABLE ROW LEVEL SECURITY;
ALTER TABLE ticket_panels ENABLE ROW LEVEL SECURITY;
ALTER TABLE modmail_threads ENABLE ROW LEVEL SECURITY;
ALTER TABLE auto_roles ENABLE ROW LEVEL SECURITY;
ALTER TABLE reaction_roles ENABLE ROW LEVEL SECURITY;
ALTER TABLE level_role_rewards ENABLE ROW LEVEL SECURITY;
ALTER TABLE setup_access_roles ENABLE ROW LEVEL SECURITY;
ALTER TABLE music_playlists ENABLE ROW LEVEL SECURITY;
ALTER TABLE music_playlist_songs ENABLE ROW LEVEL SECURITY;
ALTER TABLE afk_status ENABLE ROW LEVEL SECURITY;
ALTER TABLE reminders ENABLE ROW LEVEL SECURITY;
ALTER TABLE user_levels ENABLE ROW LEVEL SECURITY;
ALTER TABLE server_backups ENABLE ROW LEVEL SECURITY;
ALTER TABLE panel_drafts ENABLE ROW LEVEL SECURITY;
ALTER TABLE starboard_posts ENABLE ROW LEVEL SECURITY;
ALTER TABLE suggestions ENABLE ROW LEVEL SECURITY;
ALTER TABLE giveaways ENABLE ROW LEVEL SECURITY;
ALTER TABLE giveaway_entries ENABLE ROW LEVEL SECURITY;
ALTER TABLE ai_user_settings ENABLE ROW LEVEL SECURITY;
ALTER TABLE ai_messages ENABLE ROW LEVEL SECURITY;
ALTER TABLE application_forms ENABLE ROW LEVEL SECURITY;
ALTER TABLE application_submissions ENABLE ROW LEVEL SECURITY;

-- Read-only public Data API access: this is shared Discord bot data with no per-user
-- ownership. All writes happen through the bot's privileged connection.
DO $$
DECLARE
  t text;
  tables text[] := ARRAY[
    'guild_config','mod_logs','warnings','reports','tickets','ticket_topics',
    'ticket_panels','modmail_threads','auto_roles','reaction_roles',
    'level_role_rewards','setup_access_roles','music_playlists',
    'music_playlist_songs','afk_status','reminders','user_levels',
    'server_backups','panel_drafts','starboard_posts','suggestions',
    'giveaways','giveaway_entries','ai_user_settings','ai_messages',
    'application_forms','application_submissions'
  ];
BEGIN
  FOREACH t IN ARRAY tables LOOP
    EXECUTE format('DROP POLICY IF EXISTS "public_read_%1$s" ON %1$I', t);
    EXECUTE format(
      'CREATE POLICY "public_read_%1$s" ON %1$I FOR SELECT TO anon, authenticated USING (true)',
      t
    );
  END LOOP;
END $$;

-- ============ grants ============
GRANT SELECT ON guild_config, mod_logs, warnings, reports, tickets, ticket_topics,
  ticket_panels, modmail_threads, auto_roles, reaction_roles, level_role_rewards,
  setup_access_roles, music_playlists, music_playlist_songs, afk_status, reminders,
  user_levels, server_backups, panel_drafts, starboard_posts, suggestions,
  giveaways, giveaway_entries, ai_user_settings, ai_messages,
  application_forms, application_submissions
TO anon, authenticated, service_role;

GRANT INSERT, UPDATE, DELETE ON guild_config, mod_logs, warnings, reports, tickets,
  ticket_topics, ticket_panels, modmail_threads, auto_roles, reaction_roles,
  level_role_rewards, setup_access_roles, music_playlists, music_playlist_songs,
  afk_status, reminders, user_levels, server_backups, panel_drafts, starboard_posts,
  suggestions, giveaways, giveaway_entries, ai_user_settings, ai_messages,
  application_forms, application_submissions
TO service_role;

GRANT USAGE, SELECT ON ALL SEQUENCES IN SCHEMA public TO service_role;
