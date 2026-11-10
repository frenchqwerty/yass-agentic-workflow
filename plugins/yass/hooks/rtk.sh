#!/usr/bin/env bash
# PreToolUse(Bash): delegate to RTK's rewriter so shell output reaches the model compressed.
# No-op when rtk is not installed; rtk's rewrite is idempotent, so a global `rtk init -g` hook does no harm.
command -v rtk >/dev/null 2>&1 || exit 0
exec rtk hook claude
