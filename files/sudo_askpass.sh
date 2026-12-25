#!/usr/bin/env sh
# Used by SUDO_ASKPASS so Homebrew .pkg casks can authenticate non-interactively
printf '%s\n' "${HOMEBREW_LAUNCHPAD_SUDO_PASSWORD:-}"
