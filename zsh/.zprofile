# User-local binaries are optional and vary by machine.
for dir in \
  "$HOME/.local/bin" \
  "$HOME/.hermes/bin" \
  "$HOME/.hermes/profiles/lucky/home/.local/bin"; do
  [[ -d "$dir" ]] && path=("$dir" $path)
done

typeset -U path PATH
export PATH
