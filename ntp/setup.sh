#!/bin/bash
set -u

NTP_LINK_PATH="https://raw.githubusercontent.com/homcenco/setup/main/ntp"
NTP_SCRIPT_NAME="ntp-sync-cloudflare.sh"
NTP_PLIST_NAME="com.user.ntp-cloudflare.plist"
NTP_SCRIPT_DEST="/usr/local/bin/${NTP_SCRIPT_NAME}"
NTP_PLIST_DEST="/Library/LaunchDaemons/${NTP_PLIST_NAME}"
NTP_LOG="/var/log/ntp-cloudflare.log"
NTP_LABEL="com.user.ntp-cloudflare"

# Color variables
GREEN=$(tput setab 0)$(tput setaf 2)$(tput bold)
RED=$(tput setab 0)$(tput setaf 1)$(tput bold)
YELLOW=$(tput setab 0)$(tput setaf 3)$(tput bold)
RESET=$(tput sgr0)

function success(){
  echo "${GREEN} ✓ ${1} ${RESET}"
}

function error(){
  echo "${RED} ⚠ ${1} ${RESET}"
}

function alert(){
  echo "${YELLOW} → ${1} ${RESET}"
}

function abort() {
  printf "%s\n" "$@"
  exit 1
}

if [ -z "${BASH_VERSION:-}" ]; then
  abort "Bash is required to interpret this script."
fi

SUDO=""
if [ "$(id -u)" -ne 0 ]; then
  alert "Requesting sudo to install NTP LaunchDaemon..."
  SUDO="sudo"
fi

function setup_ntp_script() {
  alert "Installing ${NTP_SCRIPT_NAME} to ${NTP_SCRIPT_DEST}"
  $SUDO curl -fsSL -o "${NTP_SCRIPT_DEST}" "${NTP_LINK_PATH}/${NTP_SCRIPT_NAME}"
  $SUDO chmod 755 "${NTP_SCRIPT_DEST}"
  $SUDO chown root:wheel "${NTP_SCRIPT_DEST}"
  success "Installed ${NTP_SCRIPT_DEST}"
}

function setup_ntp_plist() {
  alert "Installing ${NTP_PLIST_NAME} to ${NTP_PLIST_DEST}"
  $SUDO curl -fsSL -o "${NTP_PLIST_DEST}" "${NTP_LINK_PATH}/${NTP_PLIST_NAME}"
  $SUDO chmod 644 "${NTP_PLIST_DEST}"
  $SUDO chown root:wheel "${NTP_PLIST_DEST}"
  success "Installed ${NTP_PLIST_DEST}"
}

function setup_ntp_log() {
  $SUDO touch "${NTP_LOG}"
  $SUDO chmod 644 "${NTP_LOG}"
  $SUDO chown root:wheel "${NTP_LOG}"
  success "Log file ready at ${NTP_LOG}"
}

function setup_ntp_daemon() {
  alert "Loading LaunchDaemon ${NTP_LABEL}"
  $SUDO launchctl bootout system "${NTP_PLIST_DEST}" 2>/dev/null || true
  $SUDO launchctl bootstrap system "${NTP_PLIST_DEST}"
  $SUDO launchctl enable "system/${NTP_LABEL}" 2>/dev/null || true
  $SUDO launchctl kickstart -k "system/${NTP_LABEL}" 2>/dev/null || true
  success "LaunchDaemon ${NTP_LABEL} loaded (every 60s → time.cloudflare.com)"
}

setup_ntp_script
setup_ntp_plist
setup_ntp_log
setup_ntp_daemon
