#!/usr/bin/env bash
# shellcheck shell=bash

# Field extraction helpers for line-oriented JSON objects.

json_is_object() {
  local line=$1
  [[ ${line:0:1} == '{' && ${line: -1} == '}' ]]
}

json_string() {
  local line=$1
  local key=$2
  printf '%s\n' "$line" | sed -nE 's/.*"'"$key"'"[[:space:]]*:[[:space:]]*"([^"]*)".*/\1/p'
}

json_scalar() {
  local line=$1
  local key=$2
  local value quote
  quote='"'
  value=$(printf '%s\n' "$line" | sed -nE 's/.*"'"$key"'"[[:space:]]*:[[:space:]]*([^,}]*).*/\1/p')
  value=${value#"$quote"}
  value=${value%"$quote"}
  printf '%s\n' "$value"
}

json_number() {
  local line=$1
  local key=$2
  local value
  value=$(json_scalar "$line" "$key")
  [[ $value =~ ^-?[0-9]+([.][0-9]+)?$ ]] || return 1
  printf '%s\n' "$value"
}

json_bool() {
  local line=$1
  local key=$2
  local value
  value=$(json_scalar "$line" "$key")
  case $value in
    true|false) printf '%s\n' "$value" ;;
    *) return 1 ;;
  esac
}

format_trace() {
  local line=$1
  local fields=$2
  local key value out=''
  local -a keys
  IFS=',' read -r -a keys <<< "$fields"
  for key in "${keys[@]}"; do
    key=${key//[[:space:]]/}
    [[ -z $key ]] && continue
    value=$(json_scalar "$line" "$key")
    [[ -z $value ]] && continue
    if [[ -n $out ]]; then
      out+='  '
    fi
    out+="$key=$value"
  done
  printf '%s\n' "$out"
}
