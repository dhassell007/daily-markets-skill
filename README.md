# Daily Markets Skill

An OpenClaw/Codex skill for fetching real-time gold and silver spot prices.

## What It Does

- Fetches current gold and silver spot prices from JM Bullion
- Calculates gold/silver ratio
- Includes retry logic and error handling
- Outputs clean JSON for easy integration
- Perfect for automated daily market reports

## Installation

1. Download `daily-markets.skill`
2. Install with ClawHub:
   ```bash
   clawhub install daily-markets.skill
   ```
   
   Or install manually with OpenClaw:
   ```bash
   openclaw skills install daily-markets.skill
   ```

## Quick Usage

Once installed, your AI agent will automatically use this skill when you ask about gold/silver prices:

- "What's the current gold price?"
- "Get me today's gold and silver spot prices"
- "What's the gold/silver ratio?"

## Automated Daily Reports

Set up a cron job for daily market reports:

```bash
openclaw cron add \
  --name "Daily Markets" \
  --cron "0 14 * * *" \
  --session isolated \
  --announce \
  --channel telegram \
  --to "YOUR_CHAT_ID" \
  --message "Run the daily markets script and send me the gold, silver, and ratio"
```

Replace:
- `YOUR_CHAT_ID` with your Telegram chat ID
- Adjust the cron schedule as needed (example: `0 14 * * *` = 2 PM UTC / 7 AM MST)

## Example Output

```
📊 Daily Markets

🥇 Gold: $4,690.53/oz
🥈 Silver: $73.75/oz
📈 Gold/Silver Ratio: 63.60:1

_Data from JM Bullion_
```

## Data Source

- **Provider**: JM Bullion (real-time spot prices)
- **Reliability**: 3 automatic retries with smart error handling
- **Update frequency**: Real-time

## Requirements

- `curl` - For HTTP requests
- `bc` - For ratio calculation
- Internet connection

## Contributing

Found a bug or have a suggestion? This skill is open source! Feel free to:
- Report issues
- Submit improvements
- Fork and customize

## License

MIT License - Free to use and modify

## Credits

Created for the OpenClaw/Codex AI agent ecosystem.
