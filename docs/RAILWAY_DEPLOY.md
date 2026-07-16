# Deploying BY BOTS to Railway

Railway will run the bot 24/7 automatically — no clicking Start, no keeping your PC on.

---

## Prerequisites

- A [Railway](https://railway.app) account (free tier works)
- Your project pushed to a GitHub repository
- Your Discord bot token and channel IDs ready

---

## Step 1 — Push to GitHub

If you haven't already:

```bash
git init
git add .
git commit -m "initial commit"
git remote add origin https://github.com/YOUR_USERNAME/by-bots.git
git push -u origin main
```

---

## Step 2 — Create a Railway project

1. Go to [railway.app](https://railway.app) → **New Project**
2. Choose **Deploy from GitHub repo**
3. Select your `by-bots` repository
4. Railway will auto-detect the `Dockerfile` at the project root and start building

---

## Step 3 — Set environment variables

In the Railway project dashboard:
**Variables** tab → add each one below.

### Required

| Variable | Description |
|---|---|
| `DISCORD_TOKEN` | Your Discord bot token |
| `DISCORD_CHANNEL_ID` | Default text channel ID to post into |
| `FACEBOOK_SOURCES` | Comma-separated Facebook group/page URLs |

### Recommended

| Variable | Value | Description |
|---|---|---|
| `CHECK_INTERVAL` | `300` | Seconds between Facebook scans |
| `SEED_ON_FIRST_RUN` | `true` | Skip posting existing posts on first boot |
| `DATABASE_PATH` | `/app/data/database.db` | SQLite file path inside container |
| `SCRAPER_MAX_RETRIES` | `4` | Retries on scrape failure |
| `SCRAPER_RETRY_DELAY` | `5` | Seconds between retries |
| `SCRAPER_SCROLLS` | `2` | Page scrolls to load feed |
| `FACEBOOK_COOKIES_ENABLED` | `false` | Disable cookie persistence (ephemeral FS) |

### Optional routing

| Variable | Description |
|---|---|
| `DISCORD_GUILD_ID` | Server ID for instant slash-command sync |
| `DISCORD_PING_ROLE_ID` | Role to @mention on new posts |
| `DISCORD_STREAMER_CHANNEL_ID` | Channel for live stream posts |
| `DISCORD_SECURITY_CHANNEL_ID` | Channel for security reminder embeds |
| `SECURITY_REMINDER_ENABLED` | `true` / `false` |
| `SECURITY_REMINDER_INTERVAL` | Seconds between security reminders |
| `DISCORD_ROUTE_<keyword>` | Route posts with keyword to a specific channel |

---

## Step 4 — Deploy

After setting variables, click **Deploy** (or push a new commit — Railway redeploys automatically on every push).

Railway will:
1. Build the Docker image (installs Python deps + Chromium)
2. Start `python src/bot.py`
3. Restart automatically if the bot crashes

---

## Notes on the ephemeral filesystem

Railway's filesystem resets on every redeploy. This means:

- **`database.db`** is wiped on each deploy → the bot enters seed mode and re-records existing posts without spamming Discord.
- **Facebook cookies** (`cookies/`) are lost on redeploy → set `FACEBOOK_COOKIES_ENABLED=false` to avoid stale-cookie warnings.

If you need persistent storage, add a Railway **Volume** mounted at `/app/data` and set `DATABASE_PATH=/app/data/database.db`.

---

## Checking logs

Railway → your service → **Logs** tab. All bot output (INFO, WARNING, ERROR) streams there in real time.

---

## Updating the bot

Just push a commit to GitHub. Railway redeploys automatically within a minute.
