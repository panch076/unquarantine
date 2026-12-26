on run
	try
		set picked to choose file with prompt "Choose apps to unquarantine:" of type {"com.apple.application-bundle"} default location (path to applications folder) with multiple selections allowed
	on error number -128
		return
	end try
	processItems(picked)
end run

on open droppedItems
	processItems(droppedItems)
end open

on processItems(theItems)
	set doneList to ""
	set failList to ""
	repeat with anItem in theItems
		set p to POSIX path of anItem
		if p ends with "/" and p is not "/" then set p to text 1 thru -2 of p
		set nm to do shell script "/usr/bin/basename " & quoted form of p
		if p does not end with ".app" then
			set failList to failList & "• " & nm & ": not an app" & linefeed
		else
			set errText to unquarantine(p)
			if errText is "" then
				set doneList to doneList & "• " & nm & linefeed
			else
				set failList to failList & "• " & nm & ": " & errText & linefeed
			end if
		end if
	end repeat
	activate
	if failList is "" then
		display dialog "Quarantine removed:" & linefeed & doneList with title "Unquarantine" buttons {"OK"} default button 1 with icon note giving up after 5
	else
		set msg to "Could not unquarantine:" & linefeed & failList
		if doneList is not "" then set msg to msg & linefeed & "Quarantine removed:" & linefeed & doneList
		display dialog msg with title "Unquarantine" buttons {"OK"} default button 1 with icon caution
	end if
end processItems

-- Returns "" on success, otherwise a reason.
on unquarantine(p)
	set q to quoted form of p
	-- The second command clears flags on symlinks themselves, which xattr -r skips.
	set cmd to "/usr/bin/xattr -dr com.apple.quarantine " & q & " 2>/dev/null; /usr/bin/find " & q & " -type l -xattrname com.apple.quarantine -exec /usr/bin/xattr -ds com.apple.quarantine {} + 2>/dev/null; true"
	try
		do shell script cmd
		if isClean(p) then return ""
		-- Files owned by root or marked read-only need an administrator.
		if not runWithTouchID(cmd) then do shell script cmd with administrator privileges
		if isClean(p) then return ""
		return "macOS blocked the change. Allow Unquarantine in System Settings > Privacy & Security > App Management, then try again."
	on error e number n
		if n is -128 then return "cancelled"
		return e
	end try
end unquarantine

-- Uses sudo when Touch ID is enabled for it (pam_tid in /etc/pam.d/sudo_local).
-- sudo -A would skip Touch ID; -S with empty input fails cleanly if it is declined.
-- Returns false if unavailable or declined, so the caller can ask for a password.
on runWithTouchID(cmd)
	try
		do shell script "/usr/bin/grep -Eqs '^[[:space:]]*auth.*pam_tid' /etc/pam.d/sudo_local /etc/pam.d/sudo"
		do shell script "/usr/bin/sudo -k -S /bin/sh -c " & quoted form of cmd & " </dev/null"
		return true
	on error
		return false
	end try
end runWithTouchID

-- Flags on symlinks have no effect, so they are not counted.
on isClean(p)
	return (do shell script "/usr/bin/find " & quoted form of p & " ! -type l -xattrname com.apple.quarantine 2>/dev/null | /usr/bin/head -n 1") is ""
end isClean
