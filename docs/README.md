# BY BOTS

Facebook community monitor that automatically forwards new posts to Discord channels with intelligent routing and security features.

## Features

* **Facebook Monitoring** - Scrapes Facebook groups/pages for new posts
* **Multi-Channel Routing** - Routes posts to specific Discord channels based on keywords
* **Security Reminders** - Automated periodic security and anti-cheat notices
* **Live Stream Detection** - Special handling for streamer announcements
* **Author Filtering** - Whitelist specific Facebook authors
* **Web Dashboard** - Browser-based control panel with live logs and statistics
* **Auto-Restart Watchdog** - Automatically restarts bot on crashes
* **Webhook Support** - Deliver posts to external HTTP endpoints

## Quick Start

1. **Install Dependencies**
   ```bash
   pip install -r requirements.txt
   python -m playwright install chromium
   ```

2. **Configure Environment**
   ```bash
   copy .env.example .env
   # Edit .env with your Discord token and channel IDs
   ```

3. **Launch Bot**
   ```bash
   start.bat
   # Choose option 2 for Web Dashboard
   ```

## Configuration

### Required Settings
```env
DISCORD_TOKEN=your_bot_token_here
DISCORD_CHANNEL_ID=your_text_channel_id_here
FACEBOOK_SOURCES=https://www.facebook.com/groups/your_group
```

### Security Reminders
```env
DISCORD_SECURITY_CHANNEL_ID=1234567890123456789
SECURITY_REMINDER_ENABLED=true
SECURITY_REMINDER_INTERVAL=300
```

### Keyword Routing
```env
DISCORD_ROUTE_maintenance_alert=1234567890123456789
DISCORD_ROUTE_event=1234567890123456789
DISCORD_ROUTE_COLOR_maintenance_alert=#FF0000
```

## Usage Options

### Web Dashboard (Recommended)
Access full control panel at http://127.0.0.1:5000
* Configuration editor
* Start/stop bot controls
* Live log viewer
* Statistics and analytics
* Integrated watchdog

### Desktop GUI
```bash
python gui.py
```

### Command Line
```bash
python bot.py
```

### Auto-Restart Watchdog
```bash
python dashboard.py --watchdog
```

## Project Structure

```
BY BOTS/
├── start.bat              # Unified launcher
├── src/                   # Source code
│   ├── bot.py             # Main bot application
│   ├── dashboard.py       # Web dashboard + watchdog
│   ├── gui.py             # Desktop interface
│   └── config.py          # Configuration loader
├── config/                # Configuration files
│   ├── .env               # Your settings
│   ├── .env.example       # Template
│   ├── requirements.txt   # Dependencies
│   └── pytest.ini         # Test configuration
├── docker/                # Docker deployment
│   ├── Dockerfile         # Container definition
│   ├── docker-compose.yml # Multi-service setup
│   └── .dockerignore      # Docker ignore rules
├── modules/               # Core functionality
│   ├── facebook_monitor.py
│   ├── discord_embed.py
│   ├── database.py
│   └── webhook_sender.py
├── templates/             # Web dashboard UI
├── tests/                 # Unit tests
└── logs/                  # Application logs
```

## Requirements

* Python 3.8+
* Discord bot token
* Facebook group/page URLs (public access)

## License

MIT License