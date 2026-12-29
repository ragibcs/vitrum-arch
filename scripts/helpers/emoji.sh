#!/usr/bin/env bash
# Vitrum — Fast Zero-Dependency Emoji & Symbol Picker
set -euo pipefail

emojis=$(cat <<'EOF'
✨ sparkles
🔥 fire
🚀 rocket
💎 gem
⚡ zap
🌊 wave
🌙 crescent moon
❄️ snowflake
🎨 palette
💻 laptop
🖥️ desktop
⌨️ keyboard
🧠 brain
❤️ red heart
💙 blue heart
💜 purple heart
✅ check mark
❌ cross mark
⚠️ warning
📌 pushpin
🔒 lock
🔓 unlock
📁 folder
📄 document
🎉 party popper
👏 clap
👍 thumbs up
🙏 folded hands
😎 sunglasses
😂 joy
🤔 thinking
👀 eyes
🎵 music
🎧 headphones
☕ coffee
🌟 glowing star
EOF
)

choice="$(printf "%s\n" "$emojis" | rofi -dmenu -i -p "󰞅 Emoji")" || exit 0
[[ -n "$choice" ]] || exit 0

symbol="${choice%% *}"
printf "%s" "$symbol" | wl-copy
notify-send -a "Vitrum" "Emoji Copied" "$symbol copied to clipboard" >/dev/null 2>&1 || true
