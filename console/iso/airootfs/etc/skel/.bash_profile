# Joynexa live shell entry point
if [[ "$(tty 2>/dev/null || true)" == /dev/tty1 && -z "${JOYNEXA_LIVE_STARTED:-}" ]]; then
  export JOYNEXA_LIVE_STARTED=1
  /usr/local/bin/joynexa-live-start
fi
