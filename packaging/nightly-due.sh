#!/usr/bin/env bash
# Does tonight's run have anything to test? Prints `yes` or `no`. nightly.yml asks before it starts the whole matrix.
#
#   bash packaging/nightly-due.sh "<cron that fired>" <commit time of next's tip, epoch> <now, epoch>
#
# yes   the weekly cron fired (day-of-week 1): once a week the matrix runs whatever changed. The runner images change
#       under an unchanged tree: Git for Windows lost its unzip that way, and only a scheduled run could see it.
# yes   next's tip is at most 36 hours old. A schedule starts late: the longest gap between two nights measured
#       31.6 hours (37 gaps, 2026-11-20 to 2026-12-28), so a 24-hour window would let a change fall between two nights.
# yes   anything that cannot be read. Unknown runs everything; only a readable old tip is a `no`.
set -uo pipefail
WINDOW_HOURS=36

cron="${1:-}"; tip="${2:-}"; now="${3:-}"
case "$cron" in *' 1') echo yes; exit 0 ;; esac
case "$tip" in ''|0*|*[!0-9]*) echo yes; exit 0 ;; esac
case "$now" in ''|0*|*[!0-9]*) echo yes; exit 0 ;; esac
if [ "$((now - tip))" -le "$((WINDOW_HOURS * 3600))" ]; then echo yes; else echo no; fi
