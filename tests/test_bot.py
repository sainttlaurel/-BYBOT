"""Unit tests for bot scheduled reminder behavior."""

from __future__ import annotations

from unittest.mock import AsyncMock

import discord
import pytest

import bot as bot_module


@pytest.mark.asyncio
async def test_send_security_reminder_sends_message(monkeypatch) -> None:
    """send_security_reminder should send exactly one embed to the security channel."""
    bot_instance = bot_module.ByBotsBot()
    mock_channel = AsyncMock()
    mock_channel.send = AsyncMock()

    monkeypatch.setattr(
        bot_module.ByBotsBot, "_resolve_channel", AsyncMock(return_value=mock_channel)
    )
    monkeypatch.setattr(
        bot_module.config, "DISCORD_SECURITY_CHANNEL_ID", 1514162841899368519
    )
    monkeypatch.setattr(
        bot_module.config, "SECURITY_REMINDER_PING_EVERYONE", False
    )

    await bot_instance.send_security_reminder()

    mock_channel.send.assert_awaited_once()
    sent_kwargs = mock_channel.send.call_args.kwargs
    # The reminder is sent as a rich embed, not raw content
    assert "embed" in sent_kwargs, "send_security_reminder should pass an embed= kwarg"
    embed: discord.Embed = sent_kwargs["embed"]
    assert isinstance(embed, discord.Embed), "embed should be a discord.Embed instance"
    # The embed title should include the security warning header
    assert embed.title is not None and "SECURITY" in embed.title.upper()


@pytest.mark.asyncio
async def test_send_security_reminder_skips_when_channel_unavailable(monkeypatch) -> None:
    """send_security_reminder should silently return when the channel cannot be resolved."""
    bot_instance = bot_module.ByBotsBot()
    resolve_mock = AsyncMock(return_value=None)
    monkeypatch.setattr(bot_module.ByBotsBot, "_resolve_channel", resolve_mock)
    monkeypatch.setattr(
        bot_module.config, "DISCORD_SECURITY_CHANNEL_ID", 1514162841899368519
    )

    await bot_instance.send_security_reminder()

    # _resolve_channel should have been called once; no send should have occurred
    resolve_mock.assert_awaited_once()
