echo "Add Quick Settings to the bar"

# A bar that was never changed follows Cuore's layout and needs nothing. One
# that was has its own shell.json, which Cuore's layout no longer reaches.
config="$HOME/.config/cuore/shell.json"

if [[ -s $config ]] && jq -e '
  (.bar.layout | type) == "object" and
  ([.bar.layout[]?[]? | (.id? // .) | tostring | sub("^cuore\\."; "")] | index("quick-settings")) == null
' "$config" >/dev/null 2>&1; then
  tmp=$(mktemp "$config.XXXXXX")
  jq '.bar.layout.right = ((.bar.layout.right // []) + [{id: "cuore.quick-settings"}])' "$config" >"$tmp"
  mv "$tmp" "$config"
fi
