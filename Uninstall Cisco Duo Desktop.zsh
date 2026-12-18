#!/bin/zsh --no-rcs

####################################################################################################
#
# Uninstall Cisco Duo Desktop
#
####################################################################################################
#
# Description
#
#   Unattended uninstall of Cisco Duo Desktop. Runs Duo's built-in uninstaller, then removes any
#   leftover services, files, and package receipts.
#
####################################################################################################
#
# HISTORY
#
#   Version 1.0.0, 12.17.2026, Mike Fredette (@beatlemike)
#
####################################################################################################

####################################################################################################
#
# Global Variables
#
####################################################################################################

# # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # #
# Duo Files
# # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # #

duo_app="/Applications/Duo Desktop.app"
duo_uninstaller="$duo_app/Contents/Library/LaunchServices/com.duosecurity.UninstallDuoDeviceHealth"
duo_pkg_id="com.duosecurity.duo-device-health"

duo_daemons=(
	com.duosecurity.duoappupdater
	com.duosecurity.DuoDesktopService
	com.duosecurity.trustedpeermessagebroker
)

duo_agents=(
	com.duosecurity.ForceLaunchDuoDesktop
	com.duosecurity.LaunchDuoDesktop
)

# # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # #
# User
# # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # #

# Get the logged in user, their UID, and their home folder
logged_in_user=$(/usr/bin/stat -f %Su /dev/console)
logged_in_uid=$(/usr/bin/id -u "$logged_in_user")
user_home=$(/usr/bin/dscl . -read "/Users/$logged_in_user" NFSHomeDirectory | /usr/bin/awk '{print $2}')

# # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # #
# Logging
# # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # #

log_dir="$user_home/Library/Logs/ORG"
log_name="Uninstall Cisco Duo Desktop $(/bin/date "+%Y-%m-%d %H.%M.%S").log"
logfile="$log_dir/$log_name"

####################################################################################################
#
# Functions
#
####################################################################################################

# # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # #
# Logging
# # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # #

# Logs a timestamped message to terminal
logMe() {
	local msg="$1"
	local notimestamp="$2"

	if [[ -z "$msg" || -n "$notimestamp" ]]; then
		echo "$msg"
		[[ -n "$logfile" ]] && echo "$msg" >> "$logfile"
		return
	fi

	local ts
	ts=$(date "+%b %e %T")

	echo "$ts $msg"
	[[ -n "$logfile" ]] && echo "$ts $msg" >> "$logfile"
}

# Logs a success message
logSuccess() {
	logMe "✅ $1"
}

# Logs a warning message
logWarn() {
	logMe "⚠️ $1"
}

# Logs an error message
logError() {
	logMe "❌ $1"
}

# Logs the closing banner and exits with the given code
exitScript() {
	logMe ""
	logMe "================================================================" "banner"
	if [[ "$1" -eq 0 ]]; then
		logMe " ✅ Uninstall Cisco Duo Desktop Complete" "banner"
	else
		logMe " ❌ Uninstall Cisco Duo Desktop Failed ($1)" "banner"
	fi
	logMe "================================================================" "banner"

	exit "$1"
}

# # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # #
# Cleanup
# # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # #

# Deletes a file or folder if it exists
removeItem() {
	local item="$1"

	if [[ ! -e "$item" ]]; then
		return
	fi

	if /bin/rm -rf "$item"; then
		logSuccess "Removed $item"
	else
		logWarn "Failed to remove $item"
	fi
}

####################################################################################################
#
# Do The Thing
#
####################################################################################################

/bin/mkdir -p "$log_dir"
/usr/sbin/chown -R "$logged_in_user" "$log_dir"
logMe ""

# # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # #
# Begin Log
# # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # #

logMe "================================================================" "banner"
logMe " Uninstall Cisco Duo Desktop" "banner"
logMe "================================================================" "banner"
logMe ""

logSuccess "Logged in user: $logged_in_user"
logSuccess "User home: $user_home"
logMe ""

# # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # #
# Quit Duo Desktop
# # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # #

logMe "----------------------------------------------------------------" "banner"
logMe " Quit Duo Desktop" "banner"
logMe "----------------------------------------------------------------" "banner"
logMe ""

if /usr/bin/pgrep -x "Duo Desktop" > /dev/null; then
	/usr/bin/pkill -x "Duo Desktop"
	/bin/sleep 2
	logSuccess "Duo Desktop quit"
else
	logSuccess "Duo Desktop not running"
fi
logMe ""

# # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # #
# Run Duo Uninstaller
# # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # #

logMe "----------------------------------------------------------------" "banner"
logMe " Run Duo Uninstaller" "banner"
logMe "----------------------------------------------------------------" "banner"
logMe ""

if [[ -x "$duo_uninstaller" ]]; then
	if "$duo_uninstaller"; then
		logSuccess "Duo uninstaller completed"
	else
		logWarn "Duo uninstaller failed, continuing with manual cleanup"
	fi
else
	logWarn "Duo uninstaller not found, continuing with manual cleanup"
fi
logMe ""

# # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # #
# Remove Services
# # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # #

logMe "----------------------------------------------------------------" "banner"
logMe " Remove Services" "banner"
logMe "----------------------------------------------------------------" "banner"
logMe ""

# Unload and remove LaunchDaemons
for daemon in "${duo_daemons[@]}"; do
	/bin/launchctl bootout "system/$daemon" 2>/dev/null
	removeItem "/Library/LaunchDaemons/$daemon.plist"
done

# Unload LaunchAgents from the user session and remove them
for agent in "${duo_agents[@]}"; do
	/bin/launchctl bootout "gui/$logged_in_uid/$agent" 2>/dev/null
	removeItem "/Library/LaunchAgents/$agent.plist"
done

logSuccess "Services removed"
logMe ""

# # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # #
# Remove Files
# # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # #

logMe "----------------------------------------------------------------" "banner"
logMe " Remove Files" "banner"
logMe "----------------------------------------------------------------" "banner"
logMe ""

removeItem "$duo_app"
removeItem "/Library/Logs/Duo"
removeItem "$user_home/Library/Caches/com.duosecurity.duo-device-health"
removeItem "$user_home/Library/Logs/Duo Desktop"
removeItem "$user_home/Library/Preferences/com.duosecurity.devicehealth.localdata.plist"
removeItem "$user_home/Library/Preferences/com.duosecurity.duo-device-health.plist"

if /usr/sbin/pkgutil --pkg-info "$duo_pkg_id" > /dev/null 2>&1; then
	/usr/sbin/pkgutil --forget "$duo_pkg_id" > /dev/null
	logSuccess "Package receipt removed"
fi
logMe ""

# # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # #
# Verify Removal
# # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # #

logMe "----------------------------------------------------------------" "banner"
logMe " Verify Removal" "banner"
logMe "----------------------------------------------------------------" "banner"
logMe ""

if [[ -e "$duo_app" ]]; then
	logError "Duo Desktop is still installed"
	exitScript 1
fi
logSuccess "Duo Desktop removed"

####################################################################################################
#
# Exit
#
####################################################################################################

exitScript 0
