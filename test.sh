# vi: lbr noet sw=2 ts=2 tw=79 wrap
# SPDX-FileCopyrightText: 2026 David Rabkin
# SPDX-License-Identifier: 0BSD
#
# Loads the freshly built module into a throwaway PAM service and drives it
# with pamtester, then asserts the authentication landed in the log. The
# service marks the module sufficient and falls back to pam_permit, so the
# stack always terminates. A trap removes the service file whether the run
# passes or fails. Both the pamtester exit status and the log line are
# checked, so the run fails if the module stops succeeding or stops logging.
# The single argument is the module to load, relative to the current
# directory.
set -e
MODULE=${1:-pamtap.so}
SERVICE=pamtap-test
LOG=/tmp/pamtap.log
PASS=s3cr3t
SVC=/etc/pam.d/$SERVICE
printf 'auth sufficient %s/%s\nauth required pam_permit.so\n' \
	"$(pwd)" "$MODULE" | sudo tee "$SVC" >/dev/null
trap 'sudo rm --force "$SVC"' EXIT
rm --force "$LOG"
printf '%s\n' "$PASS" | pamtester "$SERVICE" "$(id --user --name)" authenticate
grep --quiet "user:$(id --user --name), pass:$PASS," "$LOG"
