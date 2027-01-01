#!/usr/bin/env bash
# lint.sh — render every chezmoi template for each OS and check the results.
#   shell  shellcheck (rendered scripts + plain shell files)   lua    stylua --check
#   zsh    zsh -n                                               data   YAML / TOML / JSON parse
#   ps1    PowerShell parser (when pwsh is available)
# Uses placeholder data and an empty config, so it never reads this machine's chezmoi.toml.
set -euo pipefail

repo=$(cd "$(dirname "$0")/.." && pwd)
src="$repo/home"
out=$(mktemp -d)
trap 'rm -rf "$out"' EXIT
: >"$out/chezmoi.toml"
failures=0

fail() { printf '  FAIL %s\n' "$*"; failures=$((failures + 1)); }
section() { printf '\n== %s\n' "$1"; }

data() { # os isWSL android
  printf '{"chezmoi":{"os":"%s"},"isWSL":%s,"android":%s,"windowsUser":"user",' "$1" "$2" "$3"
  printf '"emailPersonal":"me@example.com","emailBabio":"me@example.com","emailEmergencias":"me@example.com"}'
}

section "render templates"
while IFS= read -r tmpl; do
  rel=${tmpl#"$src"/}
  # name:os:isWSL:android (linux = WSL; linux-plain = a Linux box without WSL or Android)
  for target in darwin:darwin:false:true linux:linux:true:true linux-plain:linux:false:false \
    windows:windows:false:true windows-noandroid:windows:false:false; do
    IFS=: read -r name os wsl android <<<"$target"
    dest="$out/$name/${rel%.tmpl}"
    mkdir -p "$(dirname "$dest")"
    chezmoi --config "$out/chezmoi.toml" --source "$repo" execute-template \
      --override-data "$(data "$os" "$wsl" "$android")" <"$tmpl" >"$dest" 2>"$dest.err" ||
      fail "$name $rel: $(head -1 "$dest.err")"
  done
done < <(find "$src" -name '*.tmpl' ! -name '.chezmoi.toml.tmpl' -type f)
echo "  rendered $(find "$out" -mindepth 2 -type f ! -name '*.err' | wc -l | tr -d ' ') files"

section "shell (shellcheck)"
shells=("$repo/bootstrap.sh" "$repo"/tools/*.sh "$src"/dot_config/yabai/*.sh "$src"/dot_config/yabai/executable_*)
while IFS= read -r f; do
  read -r shebang <"$f" || true
  [[ $shebang =~ ^\#!(/bin/(ba)?sh|/usr/bin/env\ (ba)?sh) ]] && shells+=("$f")
done < <(find "$out"/{darwin,linux,linux-plain} -type f ! -name '*.err' -size +0)
shellcheck -S warning "${shells[@]}" || fail "shellcheck"
echo "  ${#shells[@]} files"

section "lua (stylua)"
stylua --config-path "$src/dot_config/nvim/dot_stylua.toml" --check "$src/dot_config/nvim" >/dev/null ||
  fail "stylua (run: stylua --config-path home/dot_config/nvim/dot_stylua.toml home/dot_config/nvim)"

section "zsh (syntax)"
zsh_files=("$src"/dot_zshenv "$src"/dot_config/zsh/{dot_zshenv,dot_zshrc,dot_zprofile,env.zsh} "$src"/dot_config/zsh/conf.d/*.zsh
  "$src"/dot_config/zsh/functions/* "$out"/linux/dot_config/zsh/conf.d/*.zsh)
for f in "${zsh_files[@]}"; do zsh -n "$f" || fail "zsh $f"; done
echo "  ${#zsh_files[@]} files"

section "data (YAML / TOML / JSON)"
# yq (mise.toml) parses YAML; TOML and JSON need only the Python standard library
yaml_files=()
while IFS= read -r f; do yaml_files+=("$f"); done < <(find "$src" "$out" -type f \( -name '*.yaml' -o -name '*.yml' \))
for f in "${yaml_files[@]}"; do yq '.' "$f" >/dev/null 2>"$out/yq.err" || fail "yaml $f: $(head -1 "$out/yq.err")"; done
echo "  ${#yaml_files[@]} YAML files"
python3 - "$src" "$out" <<'PY' || fail "data files"
import json, pathlib, sys, tomllib
files = [p for d in sys.argv[1:] for p in pathlib.Path(d).rglob("*")
         if p.is_file() and p.suffix in {".toml", ".json"} and p.name != "chezmoi.toml"]
bad = 0
for p in files:
    try:
        (tomllib.loads if p.suffix == ".toml" else json.loads)(p.read_text())
    except Exception as e:  # report every broken file, not just the first
        bad += 1
        print(f"  FAIL {p}: {e}".splitlines()[0])
print(f"  {len(files)} TOML/JSON files")
sys.exit(1 if bad else 0)
PY

if command -v pwsh >/dev/null; then
  section "powershell (parser)"
  ps1=("$src"/Documents/PowerShell/*.ps1 "$repo/bootstrap.ps1")
  while IFS= read -r f; do ps1+=("$f"); done < <(find "$out"/windows{,-noandroid} -name '*.ps1' -size +0)
  for f in "${ps1[@]}"; do
    # the path goes through the environment: with -Command, extra arguments are appended to
    # the script text instead of reaching $args. Single quotes keep PowerShell's $ from bash.
    # shellcheck disable=SC2016
    PS1_FILE=$f pwsh -NoProfile -NonInteractive -Command '$e = $null
      [void][System.Management.Automation.Language.Parser]::ParseFile($env:PS1_FILE, [ref]$null, [ref]$e)
      if ($e) { $e | ForEach-Object { $_.ToString() }; exit 1 }' || fail "ps1 $f"
  done
  echo "  ${#ps1[@]} files"
fi

printf '\n%s\n' "$([ "$failures" -eq 0 ] && echo "lint: all checks passed" || echo "lint: $failures failure(s)")"
exit $((failures > 0))
