#!/usr/bin/env bash
# shellcheck shell=bash

level_rank() {
  case ${1,,} in
    trace|debug) printf '0\n' ;;
    info) printf '1\n' ;;
    warn|warning) printf '2\n' ;;
    error|fatal) printf '3\n' ;;
    *) printf '1\n' ;;
  esac
}

level_passes() {
  local actual=$1
  local minimum=$2
  local actual_rank minimum_rank
  actual_rank=$(level_rank "$actual")
  minimum_rank=$(level_rank "$minimum")
  (( actual_rank >= minimum_rank ))
}

normalize_fields() {
  local fields=$1
  fields=${fields//[[:space:]]/}
  fields=${fields#,}
  fields=${fields%,}
  printf '%s\n' "$fields"
}

field_count() {
  local fields=$1
  local count=0
  local field
  local -a parts
  IFS=',' read -r -a parts <<< "$fields"
  for field in "${parts[@]}"; do
    [[ -n $field ]] && count=$((count + 1))
  done
  printf '%s\n' "$count"
}
