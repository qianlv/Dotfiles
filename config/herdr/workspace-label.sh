#!/bin/sh
# 供 herdr [ui] tab_bar_right 状态栏使用：输出当前 workspace 名称
"${HERDR_BIN_PATH:-herdr}" workspace get "$HERDR_ACTIVE_WORKSPACE_ID" 2>/dev/null |
  python3 -c 'import json, sys
try:
    print(json.load(sys.stdin)["result"]["workspace"]["label"])
except Exception:
    pass'
