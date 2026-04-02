---
name: daily-markets
description: Fetch real-time gold and silver spot prices, calculate gold/silver ratio, and deliver formatted market reports. Use when (1) user requests daily market prices, (2) setting up automated morning market reports, (3) checking current precious metals spot prices, or (4) calculating gold/silver ratios.
---

# Daily Markets

Fetch and report real-time precious metals spot prices with automatic retry logic and error handling.

## Quick Start

Get current market data:

```bash
scripts/fetch-markets.sh
```

Output (JSON):
```json
{
  "gold": "4690.53",
  "silver": "73.75",
  "ratio": "63.60",
  "timestamp": "2026-04-02T22:23:02Z",
  "source": "JM Bullion"
}
```

## Setting Up Automated Reports

Create a daily cron job to deliver market data at a specific time:

```bash
openclaw cron add \
  --name "Daily Markets Report" \
  --cron "0 14 * * *" \
  --session isolated \
  --announce \
  --channel telegram \
  --to "YOUR_CHAT_ID" \
  --message "Fetch and send daily markets: bash PATH_TO_SKILL/scripts/fetch-markets.sh | jq -r '\"📊 Daily Markets\\n\\n🥇 Gold: $\" + .gold + \"/oz\\n🥈 Silver: $\" + .silver + \"/oz\\n📈 Gold/Silver Ratio: \" + .ratio + \":1\\n\\n_\" + .source + \"_\"'"
```

Replace:
- `YOUR_CHAT_ID` with your Telegram chat ID
- `PATH_TO_SKILL` with the full path to this skill directory
- Cron schedule (`0 14 * * *` = 7 AM MST / 2 PM UTC) as needed

## Data Source

- **Provider**: JM Bullion (https://www.jmbullion.com/charts/gold-price/)
- **Update frequency**: Real-time spot prices
- **Reliability**: 3 retry attempts with 2-second delay between attempts
- **Timeout**: 30 seconds per request

## Error Handling

The script includes:
- Automatic retry (up to 3 attempts)
- Input validation (numeric price checks)
- Graceful error messages
- Non-zero exit codes on failure

If fetching fails, check:
1. Network connectivity
2. JM Bullion site availability
3. Rate limiting (wait a few minutes and retry)

## Formatting Examples

### Telegram Message

```bash
DATA=$(scripts/fetch-markets.sh)
GOLD=$(echo "$DATA" | jq -r '.gold')
SILVER=$(echo "$DATA" | jq -r '.silver')
RATIO=$(echo "$DATA" | jq -r '.ratio')

MESSAGE="📊 *Daily Markets*

🥇 Gold: \$$GOLD/oz
🥈 Silver: \$$SILVER/oz
📈 Gold/Silver Ratio: ${RATIO}:1

_Data from JM Bullion_"

curl -s -X POST "https://api.telegram.org/bot${TELEGRAM_BOT_TOKEN}/sendMessage" \
  -d chat_id="YOUR_CHAT_ID" \
  -d text="$MESSAGE" \
  -d parse_mode="Markdown"
```

### Slack Message

```bash
DATA=$(scripts/fetch-markets.sh)
curl -X POST YOUR_WEBHOOK_URL \
  -H 'Content-Type: application/json' \
  -d @- <<EOF
{
  "text": "📊 Daily Markets",
  "blocks": [
    {
      "type": "section",
      "fields": [
        {"type": "mrkdwn", "text": "*Gold:* \$$(echo "$DATA" | jq -r '.gold')/oz"},
        {"type": "mrkdwn", "text": "*Silver:* \$$(echo "$DATA" | jq -r '.silver')/oz"}
      ]
    },
    {
      "type": "section",
      "text": {
        "type": "mrkdwn",
        "text": "*Ratio:* $(echo "$DATA" | jq -r '.ratio'):1"
      }
    }
  ]
}
EOF
```

## Requirements

- `curl` - For HTTP requests
- `bc` - For ratio calculation
- `jq` (optional) - For JSON parsing in examples
- Internet connection to JM Bullion

## Limitations

- Only fetches gold and silver (not platinum/palladium)
- Relies on JM Bullion's HTML structure (may break if they redesign)
- No historical data or price trends
- US dollar prices only

## Future Enhancements

Consider adding:
- 2-Year Treasury yield (source TBD)
- Platinum and palladium prices
- Historical price comparisons (day/week/month changes)
- Multi-currency support
- Alternative data sources with automatic failover
