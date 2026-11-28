# usage: cp.sh name  -> copies newest chrome blob to shots/name.jpg
S=/tmp/claude-tool-results/fbd1f112-4981-55d2-94f5-ca4361cc2cbe
f=$(ls -t $S/mcp-claude-in-chrome-blob-*.jpg | head -${2:-1} | tail -1)
cp "$f" /home/claude/wt/qa/docs/qa/New_Account_Audit_2026-11-28/R2_UI_shots/$1.jpg && echo $1
