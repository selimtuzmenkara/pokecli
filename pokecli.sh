#!/usr/bin/env bash

# Requirements
command -v curl >/dev/null 2>&1 || { echo "curl is required"; exit 1; }
command -v jq   >/dev/null 2>&1 || { echo "jq is required"; exit 1; }

API_BASE="https://pokeapi.co/api/v2/pokemon"

pause() {
  read -r -p "Press Enter to continue..."
}

lookup_pokemon() {
  clear
  read -r -p "Enter Pokémon name or ID: " pokemon
  response=$(curl -s "$API_BASE/$pokemon")

  if echo "$response" | jq -e '.name' >/dev/null 2>&1; then
    echo
    echo "=== Pokémon Info ==="
    echo "Name:   $(echo "$response" | jq -r '.name')"
    echo "ID:     $(echo "$response" | jq -r '.id')"
    echo "Height: $(echo "$response" | jq -r '.height')"
    echo "Weight: $(echo "$response" | jq -r '.weight')"
    echo "Types:  $(echo "$response" | jq -r '.types[].type.name' | paste -sd ", " -)"
    echo
    echo "Stats:"
    echo "$response" | jq -r '.stats[] | "\(.stat.name): \(.base_stat)"'
  else
    echo "Pokémon not found!"
  fi

  pause
}

compare_pokemon() {
  clear
  read -r -p "First Pokémon: " p1
  read -r -p "Second Pokémon: " p2

  r1=$(curl -s "$API_BASE/$p1")
  r2=$(curl -s "$API_BASE/$p2")

  if ! echo "$r1" | jq -e '.name' >/dev/null 2>&1 || \
     ! echo "$r2" | jq -e '.name' >/dev/null 2>&1; then
    echo "One or both Pokémon not found!"
    pause
    return
  fi

  echo
  echo "=== Comparison (HP / Attack / Defense) ==="
  printf "%-10s | %-5s | %-5s\n" "Stat" "$p1" "$p2"
  echo "----------------------------"
  printf "%-10s | %-5s | %-5s\n" "HP" \
    "$(echo "$r1" | jq -r '.stats[] | select(.stat.name=="hp") | .base_stat')" \
    "$(echo "$r2" | jq -r '.stats[] | select(.stat.name=="hp") | .base_stat')"
  printf "%-10s | %-5s | %-5s\n" "Attack" \
    "$(echo "$r1" | jq -r '.stats[] | select(.stat.name=="attack") | .base_stat')" \
    "$(echo "$r2" | jq -r '.stats[] | select(.stat.name=="attack") | .base_stat')"
  printf "%-10s | %-5s | %-5s\n" "Defense" \
    "$(echo "$r1" | jq -r '.stats[] | select(.stat.name=="defense") | .base_stat')" \
    "$(echo "$r2" | jq -r '.stats[] | select(.stat.name=="defense") | .base_stat')"

  pause
}

team_menu() {
  echo "[TODO] Team management"
  pause
}

while true; do
  clear
  echo "=== PokéCLI ==="
  echo "1) Look up a Pokémon"
  echo "2) Compare two Pokémon"
  echo "3) Team management"
  echo "4) Exit"
  echo
  read -r -p "Your choice (1-4): " choice

  case "$choice" in
    1) lookup_pokemon ;;
    2) compare_pokemon ;;
    3) team_menu ;;
    4) exit 0 ;;
    *) echo "Invalid choice"; pause ;;
  esac
done
