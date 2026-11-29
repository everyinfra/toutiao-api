#!/usr/bin/env bash
# 今日头条 API 的 curl 示例：所有能力都发到同一个地址，只换 action 和 params。
# curl examples for the Toutiao API: every capability uses the same URL; only action and params change.
#
#   export EVERYINFRA_API_KEY=<your API key>
#   bash examples/curl.sh profile MS4wLjABAAAA3KU9ifwN12G41E6PJRpZgIfzVrXWQ4WPF66ns54c0uw    # 用户 token（MS4w 开头）/ a user token
#   bash examples/curl.sh user_posts MS4wLjABAAAA3KU9ifwN12G41E6PJRpZgIfzVrXWQ4WPF66ns54c0uw
#   bash examples/curl.sh article https://www.toutiao.com/article/7450114952884503059/       # 文章链接 / an article url
set -euo pipefail
: "${EVERYINFRA_API_KEY:?Set EVERYINFRA_API_KEY first: https://everyinfra.com/docs#quickstart}"
action=${1:?"usage: bash examples/curl.sh <profile|user_posts|article> <value>"}
value=${2:?"value: a user token or an article url"}

case "$action" in
  profile | user_posts) params="{\"user_id\":\"$value\"}" ;;
  article)              params="{\"url\":\"$value\"}" ;;
  *) echo "unknown action: $action (use profile, user_posts or article)" >&2; exit 2 ;;
esac

curl -sS -X POST https://api.everyinfra.com/api/v1/social \
  -H "Authorization: Bearer $EVERYINFRA_API_KEY" \
  -H "Content-Type: application/json" \
  -d "{\"platform\":\"toutiao\",\"action\":\"$action\",\"params\":$params}"
echo
