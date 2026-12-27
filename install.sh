#!/data/data/com.termux/files/usr/bin/bash
# ============================================================
#  Ordinaryx Termux Tools
#  Created by Niloy Ahmed - Powered by Ordinaryx
#
#  Real installer for Termux: official Termux packages (pkg),
#  PyPI packages (pip), Go tools (go install) and upstream
#  git clones. Nothing is faked: every tool is verified with
#  `command -v` after installing, and failures are logged.
#
#  Use only on systems you own or have written permission
#  to test.
# ============================================================
set -u

VERSION="1.0.0"

# ---------- paths ----------
if [ -d "/data/data/com.termux/files/usr" ]; then
  PREFIX="${PREFIX:-/data/data/com.termux/files/usr}"
  IS_TERMUX=1
else
  PREFIX="${PREFIX:-$HOME/.ordinaryx-termux}"
  IS_TERMUX=0
fi
BIN_DIR="$PREFIX/bin"
TOOLS_DIR="${ORDINARYX_TOOLS_DIR:-$HOME/ordinaryx-tools}"
WORDLIST_DIR="${ORDINARYX_WORDLIST_DIR:-$HOME/wordlists}"
LOG_DIR="$HOME/.ordinaryx-termux-tools"
LOG_FILE="$LOG_DIR/install.log"
export GOPATH="${GOPATH:-$HOME/go}"
export PATH="$BIN_DIR:$GOPATH/bin:$PATH"
export GOFLAGS="${GOFLAGS:--buildvcs=false}"
export GOTOOLCHAIN="${GOTOOLCHAIN:-local}"

DRY_RUN=0
DO_CORE=0; DO_PYTHON=0; DO_GO=0; DO_GIT=0; DO_WORDLISTS=0; DO_HEAVY=0
ACTION="install"

# ---------- colours ----------
if [ -t 1 ]; then
  C_CYAN=$'\033[1;36m'; C_GREEN=$'\033[1;32m'; C_RED=$'\033[1;31m'
  C_YELLOW=$'\033[1;33m'; C_RESET=$'\033[0m'
else
  C_CYAN=""; C_GREEN=""; C_RED=""; C_YELLOW=""; C_RESET=""
fi

OK_LIST=()
FAIL_LIST=()
SKIP_LIST=()

banner() {
  printf '%s\n' "${C_CYAN}============================================================${C_RESET}"
  printf '%s\n' "${C_CYAN}  ORDINARYX TERMUX TOOLS  v$VERSION${C_RESET}"
  printf '%s\n' "  Created by Niloy Ahmed - Powered by Ordinaryx"
  printf '%s\n' "${C_CYAN}============================================================${C_RESET}"
}

log() { printf '%s\n' "$*"; mkdir -p "$LOG_DIR" 2>/dev/null; printf '%s\n' "$*" >> "$LOG_FILE" 2>/dev/null || true; }
ok()   { OK_LIST+=("$1");   log "${C_GREEN}[OK]${C_RESET}   $1"; }
fail() { FAIL_LIST+=("$1"); log "${C_RED}[FAIL]${C_RESET} $1 ${2:+-- $2}"; }
skip() { SKIP_LIST+=("$1"); log "${C_YELLOW}[SKIP]${C_RESET} $1 ${2:+-- $2}"; }
step() { log ""; log "${C_CYAN}>>> $*${C_RESET}"; }

# run a command, honouring --dry-run; returns its exit code
run() {
  if [ "$DRY_RUN" = "1" ]; then
    printf '  [dry-run] %s\n' "$*"
    return 0
  fi
  "$@"
}

have() { command -v "$1" >/dev/null 2>&1; }

# verify NAME [COMMAND] : success only if the command really exists
verify() {
  local name="$1" cmd="${2:-$1}"
  if [ "$DRY_RUN" = "1" ]; then ok "$name (dry-run)"; return 0; fi
  if have "$cmd"; then ok "$name -> $(command -v "$cmd")"; return 0; fi
  fail "$name" "command '$cmd' not found after install"
  return 1
}

usage() {
  cat <<'EOF'
Ordinaryx Termux Tools - real security tools installer for Termux

Usage:
  bash install.sh              Interactive menu
  bash install.sh --all        Everything (core+python+go+git+wordlists+heavy)
  bash install.sh --core       Termux pkg tools only (git, python, nmap, ...)
  bash install.sh --python     Python/pip tools (arjun, wafw00f, uro, ...)
  bash install.sh --go         Go tools (nuclei, httpx, subfinder, ffuf, ...)
  bash install.sh --git        Git-clone tools (sqlmap, XSStrike, jwt_tool, ...)
  bash install.sh --wordlists  Selected SecLists wordlists
  bash install.sh --heavy      Heavy/experimental (metasploit, hashcat, cewl)
  bash install.sh --check      Show which tools are really installed
  bash install.sh --list       List every tool this installer covers
  bash install.sh --dry-run    Print commands without running them (combine
                               with a category, e.g. --dry-run --core)
  bash install.sh --help       This help

Categories can be combined:  bash install.sh --core --python --wordlists

Notes:
  * Full install is big: keep at least 6-10 GB free and stay on Wi-Fi.
  * Go tools compile on the phone, so --go can take a long time.
  * A tool that fails is reported as [FAIL] in the summary and in
    ~/.ordinaryx-termux-tools/install.log - it is never shown as installed.
  * Use these tools only on systems you own or may legally test.
EOF
}

# ============================================================
#  Tool catalogue (single source of truth for --list/--check)
#  format: command-name
# ============================================================
ALL_COMMANDS=(
  git python pip curl wget nmap ssh openssl proot dig whois traceroute
  hydra john tor proxychains4 go ruby perl crunch
  wafw00f sublist3r arjun paramspider uro
  gobuster ffuf amass nuclei httpx katana dalfox assetfinder httprobe
  waybackurls gau qsreplace gf subfinder
  commix xsstrike jwt_tool sqlmap nikto whatweb hash-identifier dirb
  hashcat cewl msfconsole
)

list_tools() {
  banner
  cat <<'EOF'

[core] Termux pkg (official Termux / TUR / root repos)
  git python python-pip curl wget nmap openssh openssl-tool proot
  dnsutils whois traceroute hydra john tor proxychains-ng golang
  ruby perl crunch dirb hashcat (attempted; GPU limits apply)

[python] pip (PyPI)
  wafw00f sublist3r arjun paramspider uro
  requests beautifulsoup4 lxml colorama

[go] go install (upstream modules)
  gobuster ffuf amass nuclei httpx katana dalfox assetfinder
  httprobe waybackurls gau qsreplace gf subfinder

[git] upstream clones + launcher in $PREFIX/bin
  commix xsstrike jwt_tool sqlmap nikto whatweb hash-identifier

[wordlists] SecLists (selected files, full clone optional)
  common.txt, directory-list-2.3-medium.txt, raft-large-directories.txt
  subdomains-top1million-5000.txt, 10-million-password-list-top-1000000.txt
  burp-parameter-names.txt

[heavy] experimental on Termux, failure is reported honestly
  metasploit-framework (msfconsole), cewl
EOF
}

check_tools() {
  banner
  log ""
  local found=0 missing=0 c
  for c in "${ALL_COMMANDS[@]}"; do
    if have "$c"; then
      printf '  %s[installed]%s %-18s %s\n' "$C_GREEN" "$C_RESET" "$c" "$(command -v "$c")"
      found=$((found+1))
    else
      printf '  %s[missing]  %s %-18s\n' "$C_RED" "$C_RESET" "$c"
      missing=$((missing+1))
    fi
  done
  log ""
  log "Installed: $found   Missing: $missing   (of ${#ALL_COMMANDS[@]} commands)"
  log "Wordlists dir: $WORDLIST_DIR"
  [ -d "$WORDLIST_DIR" ] && ls -1 "$WORDLIST_DIR" 2>/dev/null | sed 's/^/  wordlist: /'
  return 0
}

# ============================================================
#  Installers
# ============================================================
preflight() {
  if [ "$IS_TERMUX" != "1" ] && [ "$DRY_RUN" != "1" ]; then
    log "${C_YELLOW}Warning:${C_RESET} this does not look like Termux."
    log "pkg-based steps will fail here; use --dry-run to preview, or run inside Termux."
  fi
  mkdir -p "$LOG_DIR" "$TOOLS_DIR" "$WORDLIST_DIR" "$BIN_DIR" 2>/dev/null || true
  log "Ordinaryx Termux Tools v$VERSION - $(date '+%Y-%m-%d %H:%M:%S' 2>/dev/null)"
  log "PREFIX=$PREFIX  TOOLS_DIR=$TOOLS_DIR  WORDLIST_DIR=$WORDLIST_DIR"
}

pkg_install() {
  # pkg_install <package> [command-to-verify|- for libraries]
  local pkg="$1" cmd="${2:-$1}"
  if [ "$cmd" != "-" ] && have "$cmd"; then skip "$pkg" "already installed"; OK_LIST+=("$pkg (already)"); return 0; fi
  step "pkg install $pkg"
  if run pkg install -y "$pkg"; then
    if [ "$cmd" = "-" ]; then ok "$pkg (library)"; else verify "$pkg" "$cmd"; fi
  else
    fail "$pkg" "pkg could not install it (not in enabled repos for this device?)"
  fi
}

install_core() {
  step "Updating Termux packages"
  run pkg update -y || fail "pkg update" "continuing anyway"
  # Extra official Termux repos: TUR carries many security tools,
  # root-repo carries a few more. Enabling them is optional.
  for repo in tur-repo root-repo x11-repo; do
    run pkg install -y "$repo" >/dev/null 2>&1 && log "enabled $repo" || log "could not enable $repo (continuing)"
  done
  run pkg update -y >/dev/null 2>&1 || true

  # build/runtime dependencies other categories need
  pkg_install clang clang
  pkg_install make make
  pkg_install pkg-config pkg-config
  pkg_install libffi -
  pkg_install libxml2 -
  pkg_install libxslt -
  pkg_install openssl openssl
  pkg_install zlib -

  # the requested core tools: package -> command it provides
  pkg_install git git
  pkg_install python python
  pkg_install curl curl
  pkg_install wget wget
  pkg_install nmap nmap
  pkg_install openssh ssh
  pkg_install openssl-tool openssl
  pkg_install proot proot
  pkg_install dnsutils dig
  pkg_install whois whois
  pkg_install traceroute traceroute
  pkg_install hydra hydra
  pkg_install john john
  pkg_install tor tor
  pkg_install proxychains-ng proxychains4
  pkg_install golang go
  pkg_install ruby ruby
  pkg_install perl perl
  pkg_install crunch crunch
  pkg_install dirb dirb
  # python-pip: Termux python ships pip; make sure it is current
  if have python || [ "$DRY_RUN" = "1" ]; then
    step "python -m pip (ensure pip)"
    run python -m ensurepip --upgrade >/dev/null 2>&1 || true
    verify "python-pip" pip || verify "python-pip" pip3
  else
    fail "python-pip" "python itself is missing"
  fi
  # lxml compiles badly via pip on Termux; prefer the packaged build if present
  run pkg install -y python-lxml >/dev/null 2>&1 && log "python-lxml installed" || log "python-lxml package not available; pip will try in --python"
}

pip_install() {
  # pip_install <pypi-name> [command-to-verify]
  local name="$1" cmd="${2:-$1}"
  if [ -n "$cmd" ] && have "$cmd"; then skip "$name" "already installed"; OK_LIST+=("$name (already)"); return 0; fi
  step "pip install $name"
  if run python -m pip install --upgrade "$name"; then
    if [ -n "$cmd" ]; then verify "$name" "$cmd"; else ok "$name (library)"; fi
  else
    fail "$name" "pip install failed"
  fi
}

install_python() {
  if ! have python && [ "$DRY_RUN" != "1" ]; then fail "python tools" "run --core first"; return; fi
  step "Upgrading pip / setuptools / wheel"
  run python -m pip install --upgrade pip setuptools wheel || true
  # libraries first (other tools depend on them)
  pip_install requests ""
  pip_install beautifulsoup4 ""
  pip_install colorama ""
  pip_install lxml ""
  # tools
  pip_install wafw00f wafw00f
  pip_install sublist3r sublist3r
  pip_install arjun arjun
  pip_install paramspider paramspider
  pip_install uro uro
}

go_install() {
  # go_install <command> <module@version>
  local cmd="$1" mod="$2"
  if have "$cmd"; then skip "$cmd" "already installed"; OK_LIST+=("$cmd (already)"); return 0; fi
  step "go install $mod"
  if run go install "$mod"; then
    # go puts binaries in $GOPATH/bin; link into $PREFIX/bin too
    if [ "$DRY_RUN" != "1" ] && [ -x "$GOPATH/bin/$cmd" ]; then
      ln -sf "$GOPATH/bin/$cmd" "$BIN_DIR/$cmd" 2>/dev/null || true
    fi
    verify "$cmd" "$cmd"
  else
    fail "$cmd" "go build failed (see log above)"
  fi
}

install_go() {
  if ! have go && [ "$DRY_RUN" != "1" ]; then
    step "Installing golang first"
    pkg_install golang go
  fi
  if ! have go && [ "$DRY_RUN" != "1" ]; then fail "go tools" "golang is missing"; return; fi
  mkdir -p "$GOPATH/bin" 2>/dev/null || true
  go_install gobuster     github.com/OJ/gobuster/v3@latest
  go_install ffuf         github.com/ffuf/ffuf/v2@latest
  go_install nuclei       github.com/projectdiscovery/nuclei/v3/cmd/nuclei@latest
  go_install httpx        github.com/projectdiscovery/httpx/cmd/httpx@latest
  go_install katana       github.com/projectdiscovery/katana/cmd/katana@latest
  go_install subfinder    github.com/projectdiscovery/subfinder/v2/cmd/subfinder@latest
  go_install dalfox       github.com/hahwul/dalfox/v2@latest
  go_install assetfinder  github.com/tomnomnom/assetfinder@latest
  go_install httprobe     github.com/tomnomnom/httprobe@latest
  go_install waybackurls  github.com/tomnomnom/waybackurls@latest
  go_install gau          github.com/lc/gau/v2/cmd/gau@latest
  go_install qsreplace    github.com/tomnomnom/qsreplace@latest
  go_install gf           github.com/tomnomnom/gf@latest
  # amass is the heaviest Go build; do it last so the rest land first
  go_install amass        github.com/owasp-amass/amass/v4/cmd/amass@latest
  # gf patterns (real upstream pattern files)
  if have gf || [ "$DRY_RUN" = "1" ]; then
    step "Installing gf patterns"
    run mkdir -p "$HOME/.gf"
    if [ ! -d "$TOOLS_DIR/Gf-Patterns" ]; then
      run git clone --depth 1 https://github.com/1ndianl33t/Gf-Patterns "$TOOLS_DIR/Gf-Patterns" || true
    fi
    if [ "$DRY_RUN" != "1" ] && [ -d "$TOOLS_DIR/Gf-Patterns" ]; then
      cp -f "$TOOLS_DIR/Gf-Patterns"/*.json "$HOME/.gf/" 2>/dev/null && ok "gf patterns" || fail "gf patterns"
    fi
  fi
}

# make_wrapper <command> <exec-line...>
make_wrapper() {
  local cmd="$1"; shift
  if [ "$DRY_RUN" = "1" ]; then printf '  [dry-run] wrapper %s -> %s\n' "$BIN_DIR/$cmd" "$*"; return 0; fi
  {
    printf '#!/data/data/com.termux/files/usr/bin/bash\n'
    printf '# Ordinaryx Termux Tools launcher for %s\n' "$cmd"
    printf 'exec %s "$@"\n' "$*"
  } > "$BIN_DIR/$cmd" && chmod +x "$BIN_DIR/$cmd"
}

# git_tool <command> <repo-url> <dir> <entrypoint-relative> <runner>
# runner: python | perl | ruby | bash | none
git_tool() {
  local cmd="$1" url="$2" dir="$3" entry="$4" runner="$5"
  local dest="$TOOLS_DIR/$dir"
  if have "$cmd" && [ -d "$dest" ]; then skip "$cmd" "already installed"; OK_LIST+=("$cmd (already)"); return 0; fi
  step "git clone $url"
  if [ -d "$dest/.git" ]; then
    run git -C "$dest" pull --ff-only || log "pull failed, keeping existing clone"
  else
    run git clone --depth 1 "$url" "$dest" || { fail "$cmd" "git clone failed"; return; }
  fi
  # python requirements, when the upstream project ships them
  if [ "$runner" = "python" ] && [ -f "$dest/requirements.txt" ]; then
    step "pip install -r $dir/requirements.txt"
    run python -m pip install -r "$dest/requirements.txt" || log "some requirements failed for $cmd"
  fi
  case "$runner" in
    python) make_wrapper "$cmd" "python \"$dest/$entry\"" ;;
    perl)   make_wrapper "$cmd" "perl \"$dest/$entry\"" ;;
    ruby)   make_wrapper "$cmd" "ruby \"$dest/$entry\"" ;;
    bash)   make_wrapper "$cmd" "bash \"$dest/$entry\"" ;;
    *)      make_wrapper "$cmd" "\"$dest/$entry\"" ;;
  esac
  if [ "$DRY_RUN" != "1" ] && [ ! -f "$dest/$entry" ]; then
    fail "$cmd" "entrypoint $entry not found in clone"
    return
  fi
  verify "$cmd" "$cmd"
}

install_git() {
  if ! have git; then pkg_install git git; fi
  git_tool commix         https://github.com/commixproject/commix.git        commix          commix.py          python
  git_tool xsstrike       https://github.com/s0md3v/XSStrike.git             XSStrike        xsstrike.py        python
  git_tool jwt_tool       https://github.com/ticarpi/jwt_tool.git            jwt_tool        jwt_tool.py        python
  git_tool sqlmap         https://github.com/sqlmapproject/sqlmap.git        sqlmap          sqlmap.py          python
  git_tool nikto          https://github.com/sullo/nikto.git                 nikto           program/nikto.pl   perl
  git_tool whatweb        https://github.com/urbanadventurer/WhatWeb.git     WhatWeb         whatweb            ruby
  git_tool hash-identifier https://github.com/blackploit/hash-identifier.git hash-identifier hash-id.py         python
}

# SecLists selected files: local-name|repo-relative-path
SECLISTS_FILES=(
  "common.txt|Discovery/Web-Content/common.txt"
  "directory-list-2.3-medium.txt|Discovery/Web-Content/directory-list-2.3-medium.txt"
  "raft-large-directories.txt|Discovery/Web-Content/raft-large-directories.txt"
  "subdomains-top1million-5000.txt|Discovery/DNS/subdomains-top1million-5000.txt"
  "10-million-password-list-top-1000000.txt|Passwords/Common-Credentials/10-million-password-list-top-1000000.txt"
  "burp-parameter-names.txt|Discovery/Web-Content/burp-parameter-names.txt"
)

install_wordlists() {
  step "Downloading selected SecLists wordlists to $WORDLIST_DIR"
  local entry name path url dest
  for entry in "${SECLISTS_FILES[@]}"; do
    name="${entry%%|*}"; path="${entry#*|}"
    url="https://raw.githubusercontent.com/danielmiessler/SecLists/master/$path"
    dest="$WORDLIST_DIR/$name"
    if [ -s "$dest" ]; then skip "$name" "already downloaded"; OK_LIST+=("$name (already)"); continue; fi
    if run curl -fL --retry 3 -o "$dest" "$url"; then
      if [ "$DRY_RUN" = "1" ]; then
        ok "$name (dry-run)"
      elif [ -s "$dest" ]; then
        ok "$name ($(wc -l < "$dest") lines)"
      else
        fail "$name" "downloaded file is empty"
      fi
    else
      fail "$name" "download failed: $url"
    fi
  done
  log ""
  log "Want the complete SecLists (large, ~1 GB+)? Run:"
  log "  git clone --depth 1 https://github.com/danielmiessler/SecLists ~/wordlists/SecLists-full"
}

install_heavy() {
  step "Heavy / experimental tools (failures here are normal on some phones)"

  # hashcat: try the package; real cracking needs a GPU Termux cannot use,
  # so even a successful install is mostly for hash-mode reference.
  pkg_install hashcat hashcat

  # cewl: Ruby gem
  if have cewl; then skip "cewl" "already installed"; OK_LIST+=("cewl (already)");
  elif have gem || [ "$DRY_RUN" = "1" ]; then
    step "gem install cewl"
    if run gem install cewl; then verify "cewl" cewl; else fail "cewl" "gem install failed"; fi
  else
    fail "cewl" "ruby/gem missing - run --core first"
  fi

  # metasploit-framework: upstream clone + bundler. Very large, slow,
  # and frequently broken by Android/ruby version changes. Attempted
  # honestly; if bundler fails, msfconsole will NOT be faked.
  if have msfconsole; then
    skip "metasploit" "already installed"; OK_LIST+=("metasploit (already)")
  else
    step "metasploit-framework (large download, experimental on Termux)"
    pkg_install ruby ruby
    pkg_install libxml2 -
    pkg_install libxslt -
    pkg_install postgresql postgresql || true
    local dest="$TOOLS_DIR/metasploit-framework"
    if [ -d "$dest/.git" ]; then
      run git -C "$dest" pull --ff-only || true
    else
      run git clone --depth 1 https://github.com/rapid7/metasploit-framework.git "$dest" \
        || { fail "metasploit" "git clone failed"; return; }
    fi
    if have gem || [ "$DRY_RUN" = "1" ]; then
      run gem install bundler || true
      step "bundle install (this can take a very long time)"
      if [ "$DRY_RUN" = "1" ]; then
        printf '  [dry-run] (cd %s && bundle install)\n' "$dest"
        ok "metasploit (dry-run)"
      elif (cd "$dest" && bundle install); then
        make_wrapper msfconsole "ruby \"$dest/msfconsole\""
        make_wrapper msfvenom   "ruby \"$dest/msfvenom\""
        verify "metasploit" msfconsole
      else
        fail "metasploit" "bundle install failed on this device/ruby version - clone kept at $dest"
      fi
    else
      fail "metasploit" "gem missing"
    fi
  fi
}

summary() {
  log ""
  log "${C_CYAN}==================== SUMMARY ====================${C_RESET}"
  log "${C_GREEN}OK (${#OK_LIST[@]}):${C_RESET} ${OK_LIST[*]:-none}"
  log "${C_YELLOW}Skipped/already (${#SKIP_LIST[@]}):${C_RESET} ${SKIP_LIST[*]:-none}"
  if [ "${#FAIL_LIST[@]}" -gt 0 ]; then
    log "${C_RED}Failed (${#FAIL_LIST[@]}):${C_RESET} ${FAIL_LIST[*]}"
    log "Failed tools are NOT installed. Check the log: $LOG_FILE"
    log "Re-running the same command retries only what is missing."
  else
    log "${C_GREEN}Failed: none${C_RESET}"
  fi
  log ""
  log "Check everything any time:  bash install.sh --check"
  log "Tools folder: $TOOLS_DIR    Wordlists: $WORDLIST_DIR"
}

menu() {
  banner
  cat <<'EOF'

  1) Full install      - everything (big, long; 6-10 GB free)
  2) Core only         - git, python, nmap, hydra, john, tor, ...
  3) Core + Python     - core plus arjun, wafw00f, uro, ...
  4) Go tools          - nuclei, httpx, subfinder, ffuf, ...
  5) Git tools         - sqlmap, XSStrike, jwt_tool, nikto, ...
  6) Wordlists         - selected SecLists files
  7) Check installed   - what is really on this phone
  0) Exit
EOF
  printf 'Choose [0-7]: '
  local choice
  read -r choice || choice=0
  case "$choice" in
    1) DO_CORE=1; DO_PYTHON=1; DO_GO=1; DO_GIT=1; DO_WORDLISTS=1; DO_HEAVY=1 ;;
    2) DO_CORE=1 ;;
    3) DO_CORE=1; DO_PYTHON=1 ;;
    4) DO_GO=1 ;;
    5) DO_GIT=1 ;;
    6) DO_WORDLISTS=1 ;;
    7) ACTION="check" ;;
    *) log "Bye."; exit 0 ;;
  esac
}

main() {
  local any=0
  while [ $# -gt 0 ]; do
    case "$1" in
      --all)       DO_CORE=1; DO_PYTHON=1; DO_GO=1; DO_GIT=1; DO_WORDLISTS=1; DO_HEAVY=1; any=1 ;;
      --core)      DO_CORE=1; any=1 ;;
      --python)    DO_PYTHON=1; any=1 ;;
      --go)        DO_GO=1; any=1 ;;
      --git)       DO_GIT=1; any=1 ;;
      --wordlists) DO_WORDLISTS=1; any=1 ;;
      --heavy)     DO_HEAVY=1; any=1 ;;
      --check)     ACTION="check"; any=1 ;;
      --list)      ACTION="list"; any=1 ;;
      --dry-run)   DRY_RUN=1 ;;
      --help|-h)   usage; exit 0 ;;
      --version)   echo "Ordinaryx Termux Tools v$VERSION"; exit 0 ;;
      *) echo "Unknown option: $1"; usage; exit 2 ;;
    esac
    shift
  done

  if [ "$ACTION" = "list" ]; then list_tools; exit 0; fi
  if [ "$ACTION" = "check" ]; then check_tools; exit 0; fi
  if [ "$any" = "0" ]; then
    if [ -t 0 ]; then menu; else DO_CORE=1; DO_PYTHON=1; DO_GO=1; DO_GIT=1; DO_WORDLISTS=1; fi
    if [ "$ACTION" = "check" ]; then check_tools; exit 0; fi
  fi

  banner
  preflight
  [ "$DO_CORE" = "1" ]      && install_core
  [ "$DO_PYTHON" = "1" ]    && install_python
  [ "$DO_GO" = "1" ]        && install_go
  [ "$DO_GIT" = "1" ]       && install_git
  [ "$DO_WORDLISTS" = "1" ] && install_wordlists
  [ "$DO_HEAVY" = "1" ]     && install_heavy
  summary
  # non-zero exit if anything failed, so scripts/CI can tell
  [ "${#FAIL_LIST[@]}" -eq 0 ]
}

main "$@"
