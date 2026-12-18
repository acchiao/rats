import asyncio

from config.websocket import websocket_application


def run_session(events):
    """Feed events to the websocket app and return what it sent."""
    incoming = iter(events)
    sent = []

    async def receive():
        return next(incoming)

    async def send(message):
        sent.append(message)

    asyncio.run(websocket_application({"type": "websocket"}, receive, send))
    return sent


def test_ping_gets_pong_and_binary_frame_is_ignored():
    sent = run_session(
        [
            {"type": "websocket.connect"},
            {"type": "websocket.receive", "bytes": b"\x00"},
            {"type": "websocket.receive", "text": "ping"},
            {"type": "websocket.disconnect"},
        ],
    )
    assert sent == [
        {"type": "websocket.accept"},
        {"type": "websocket.send", "text": "pong!"},
    ]
