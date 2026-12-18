#!/bin/zsh --no-rcs

####################################################################################################
#
# Configure Cisco Duo Desktop
#
####################################################################################################
#
# Description
#
#   Pre-stages Cisco Duo Desktop managed settings, since Duo Desktop 7.x has no MDM profile
#   support for them. Run before the Duo Desktop installer policy.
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

duo_dir="/Library/Application Support/Duo/Duo Device Health"
config_plist="$duo_dir/Config.plist"
row_plist="$duo_dir/RowDisplayConfiguration.plist"

# # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # #
# User
# # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # #

# Get the logged in user and their home folder
logged_in_user=$(/usr/bin/stat -f %Su /dev/console)
user_home=$(/usr/bin/dscl . -read "/Users/$logged_in_user" NFSHomeDirectory | /usr/bin/awk '{print $2}')

# # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # #
# Logging
# # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # #

log_dir="$user_home/Library/Logs/ORG"
log_name="Configure Cisco Duo Desktop $(/bin/date "+%Y-%m-%d %H.%M.%S").log"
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
		logMe " ✅ Configure Cisco Duo Desktop Complete" "banner"
	else
		logMe " ❌ Configure Cisco Duo Desktop Failed ($1)" "banner"
	fi
	logMe "================================================================" "banner"

	exit "$1"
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
logMe " Configure Cisco Duo Desktop" "banner"
logMe "================================================================" "banner"
logMe ""

logSuccess "Logged in user: $logged_in_user"
logSuccess "User home: $user_home"
logMe ""

# # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # #
# Create Application Support Directory
# # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # #

logMe "----------------------------------------------------------------" "banner"
logMe " Create Application Support Directory" "banner"
logMe "----------------------------------------------------------------" "banner"
logMe ""

# Create the directory and suppress auto-launch after install
if ! /bin/mkdir -p "$duo_dir"; then
	logError "Failed to create $duo_dir"
	exitScript 1
fi
logSuccess "Application Support created"

if ! /usr/bin/touch "$duo_dir/NoAutoLaunchAfterInstall"; then
	logError "Failed to create NoAutoLaunchAfterInstall"
	exitScript 2
fi
logSuccess "NoAutoLaunchAfterInstall created"
logMe ""

# # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # #
# Disable automatic updates
# # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # #

logMe "----------------------------------------------------------------" "banner"
logMe " Disable Automatic Updates" "banner"
logMe "----------------------------------------------------------------" "banner"
logMe ""

# Disable automatic updates and error/usage reporting
if ! /usr/bin/defaults write "$config_plist" DisabledByAdministrator -bool true; then
	logError "Failed to disable automatic updates"
	exitScript 3
fi
logSuccess "Automatic updates disabled"

if ! /usr/bin/defaults write "$config_plist" DisableErrorReporting -bool true; then
	logError "Failed to disable error reporting"
	exitScript 4
fi
logSuccess "Error reporting disabled"
logMe ""

# # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # #
# Hide Health Check Rows
# # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # #

logMe "----------------------------------------------------------------" "banner"
logMe " Hide Health Check Rows" "banner"
logMe "----------------------------------------------------------------" "banner"
logMe ""

for row_key in Updates_RowHidden Password_RowHidden Encryption_RowHidden Firewall_RowHidden; do
	if ! /usr/bin/defaults write "$row_plist" "$row_key" -bool true; then
		logError "Failed to set $row_key"
		exitScript 5
	fi
	logSuccess "$row_key set"
done
logMe ""

# # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # #
# Set file permissions
# # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # #

logMe "----------------------------------------------------------------" "banner"
logMe " Set File Permissions" "banner"
logMe "----------------------------------------------------------------" "banner"
logMe ""

# Ensure root ownership and readable permissions for standard users
if ! /usr/sbin/chown -R root:wheel "$duo_dir"; then
	logError "Failed to set root:wheel ownership on $duo_dir"
	exitScript 6
fi
logSuccess "Ownership set to root:wheel"

if ! /bin/chmod 755 "$duo_dir"; then
	logError "Failed to set 755 on $duo_dir"
	exitScript 7
fi
logSuccess "Directory permissions set to 755"

if ! /bin/chmod 644 "$config_plist"; then
	logError "Failed to set 644 on $config_plist"
	exitScript 8
fi
logSuccess "Config.plist permissions set to 644"

if ! /bin/chmod 644 "$row_plist"; then
	logError "Failed to set 644 on $row_plist"
	exitScript 9
fi
logSuccess "RowDisplayConfiguration.plist permissions set to 644"

####################################################################################################
#
# Exit
#
####################################################################################################

exitScript 0