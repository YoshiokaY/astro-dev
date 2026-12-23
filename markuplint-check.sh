#!/bin/sh

# markuplint を実行し、エラーがあればPRに表示して失敗させる（警告のみの場合は成功）
REPORT=markuplint-report.json

if pnpm run lint:markup:ci; then
    echo "Success: No errors found by markuplint."
    rm -f "$REPORT"
    exit 0
fi

echo "Error: markuplint found issues or failed to run."
# エラー詳細をGitHub Actionsの注釈として出力
jq -r --arg root "$PWD/" '.[] | select(.severity == "error") | "::error file=\(.filePath | ltrimstr($root)),line=\(.line),col=\(.col)::\(.message) (\(.ruleId)) \(.raw | gsub("\\s+"; " ") | .[0:100])"' "$REPORT"
rm -f "$REPORT"
exit 1
