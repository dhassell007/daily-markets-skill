#!/bin/bash
# Daily markets data fetcher
# Fetches gold/silver spot prices and calculates gold/silver ratio
# Data source: JM Bullion

set -e  # Exit on error

# Fetch gold and silver spot prices from JM Bullion with retry logic
fetch_prices() {
  local max_attempts=3
  local attempt=1
  local prices=""
  
  while [ $attempt -le $max_attempts ]; do
    prices=$(curl -s --max-time 30 'https://www.jmbullion.com/charts/gold-price/' \
      -H 'User-Agent: Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36' \
      | grep -o 'data-price="[0-9.]*"' | head -2 | sed 's/data-price="//g' | sed 's/"//g')
    
    if [ -n "$prices" ]; then
      echo "$prices"
      return 0
    fi
    
    echo "Attempt $attempt failed, retrying..." >&2
    attempt=$((attempt + 1))
    sleep 2
  done
  
  return 1
}

# Main execution
main() {
  # Fetch prices
  PRICES=$(fetch_prices)
  
  if [ -z "$PRICES" ]; then
    echo "ERROR: Failed to fetch prices after multiple attempts" >&2
    exit 1
  fi
  
  # Parse gold and silver prices
  GOLD=$(echo "$PRICES" | head -1)
  SILVER=$(echo "$PRICES" | tail -1)
  
  # Validate prices are numeric
  if ! [[ "$GOLD" =~ ^[0-9.]+$ ]] || ! [[ "$SILVER" =~ ^[0-9.]+$ ]]; then
    echo "ERROR: Invalid price data (Gold: $GOLD, Silver: $SILVER)" >&2
    exit 1
  fi
  
  # Calculate gold/silver ratio with error handling
  if [ "$SILVER" != "0" ] && command -v bc >/dev/null 2>&1; then
    RATIO=$(echo "scale=2; $GOLD / $SILVER" | bc)
  else
    RATIO="N/A"
  fi
  
  # Output in JSON format for easy parsing
  cat <<EOF
{
  "gold": "$GOLD",
  "silver": "$SILVER",
  "ratio": "$RATIO",
  "timestamp": "$(date -u +%Y-%m-%dT%H:%M:%SZ)",
  "source": "JM Bullion"
}
EOF
}

# Run main function
main "$@"
