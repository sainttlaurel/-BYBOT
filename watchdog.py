#!/usr/bin/env python3
"""
watchdog.py - Simple Watchdog for BY BOTS

Monitors the bot process and automatically restarts it if it crashes.
"""

import os
import sys
import time
import subprocess
import logging
from pathlib import Path

# Project root is the directory containing this file
PROJECT_ROOT = Path(__file__).resolve().parent
BOT_SCRIPT = PROJECT_ROOT / "src" / "bot.py"
LOCK_FILE = PROJECT_ROOT / ".bybots.lock"
LOG_DIR = PROJECT_ROOT / "logs"

# Ensure logs directory exists before setting up file handler
LOG_DIR.mkdir(parents=True, exist_ok=True)

# Setup logging
logging.basicConfig(
    level=logging.INFO,
    format="%(asctime)s [%(levelname)s] watchdog: %(message)s",
    handlers=[
        logging.StreamHandler(),
        logging.FileHandler(str(LOG_DIR / "watchdog.log"), encoding="utf-8"),
    ],
)
logger = logging.getLogger("watchdog")


def is_bot_running() -> bool:
    """Check if bot is already running by looking for the lock file with a valid PID."""
    if not LOCK_FILE.exists():
        return False
    try:
        pid = int(LOCK_FILE.read_text(encoding="utf-8").strip())
        # Signal 0 tests for process existence (POSIX). On Windows use tasklist.
        if sys.platform == "win32":
            out = subprocess.check_output(
                f'tasklist /fi "PID eq {pid}"', shell=True
            ).decode("utf-8", errors="ignore")
            return str(pid) in out and "python" in out.lower()
        else:
            os.kill(pid, 0)
            return True
    except (ValueError, FileNotFoundError):
        return False
    except OSError:
        # Process not running — remove stale lock file
        try:
            LOCK_FILE.unlink()
        except OSError:
            pass
        return False


def start_bot() -> "subprocess.Popen | None":
    """Start the bot as a subprocess and return the Popen handle, or None on failure."""
    logger.info("Starting bot: %s", BOT_SCRIPT)
    try:
        process = subprocess.Popen(
            [sys.executable, str(BOT_SCRIPT)],
            cwd=str(PROJECT_ROOT),
            stdout=subprocess.PIPE,
            stderr=subprocess.PIPE,
            text=True,
        )
        # Give the bot a few seconds to initialise before declaring success/failure
        time.sleep(5)
        if process.poll() is None:
            logger.info("Bot started successfully (PID: %d).", process.pid)
            return process
        else:
            stdout, stderr = process.communicate()
            logger.error(
                "Bot failed to start (exit code %d).\nSTDOUT: %s\nSTDERR: %s",
                process.returncode,
                stdout.strip(),
                stderr.strip(),
            )
            return None
    except Exception as exc:
        logger.error("Failed to start bot: %s", exc)
        return None


def main() -> None:
    """Main watchdog loop."""
    logger.info("BY BOTS Watchdog started (project root: %s).", PROJECT_ROOT)
    restart_count = 0
    max_restarts = 10
    restart_delay = 30  # seconds between restart attempts

    while True:
        try:
            if not is_bot_running():
                if restart_count >= max_restarts:
                    logger.error(
                        "Maximum restart attempts (%d) reached. Stopping watchdog.",
                        max_restarts,
                    )
                    break

                logger.warning(
                    "Bot is not running. Attempting to restart... (attempt %d/%d)",
                    restart_count + 1,
                    max_restarts,
                )

                process = start_bot()
                if process:
                    restart_count = 0  # Reset counter on successful start

                    # Monitor the process
                    while process.poll() is None:
                        time.sleep(10)

                    logger.warning(
                        "Bot process ended (exit code: %d).", process.returncode
                    )
                    restart_count += 1

                    if restart_count < max_restarts:
                        logger.info(
                            "Waiting %d seconds before restart...", restart_delay
                        )
                        time.sleep(restart_delay)
                else:
                    restart_count += 1
                    logger.info(
                        "Waiting %d seconds before retry...", restart_delay
                    )
                    time.sleep(restart_delay)
            else:
                # Bot is running — check again in 30 seconds
                time.sleep(30)

        except KeyboardInterrupt:
            logger.info("Watchdog interrupted by user.")
            break
        except Exception as exc:
            logger.error("Watchdog error: %s", exc)
            time.sleep(restart_delay)


if __name__ == "__main__":
    main()
