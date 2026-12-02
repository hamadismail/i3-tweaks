#!/usr/bin/env bash
# ┌────────────────────────────────────────────────────────────────────────────┐
# │  Crimson — updater (for machines that already ran ./install.sh)            │
# │                                                                            │
# │  ./update.sh               pull the repo, sync what changed, reload sway  │
# │  ./update.sh --dry-run     show what would change, change nothing         │
# │  ./update.sh --yes         don't ask (backups are still made)             │
# │  ./update.sh --no-pull     use the repo as it is (skip git pull)          │
# │  ./update.sh --full        compare every file, not just what changed      │
# │  ./update.sh --no-packages skip installing newly added packages           │
# └────────────────────────────────────────────────────────────────────────────┘
#
# How it decides what to touch
#   · It remembers the commit it last applied (~/.local/state/crimson/
#     installed-commit) and syncs only files changed since then. With no record
#     yet (installed before update.sh existed) it compares every file once.
#   · A file you edited yourself is backed up to ~/.config-backup/update-<date>/
#     before it's replaced. Per-machine files are never touched:
#     sway/config.d/99-local.conf, sway/env, zsh/local.zsh.
#   · Files removed from the repo are removed locally only if you never edited them.
#   · System files (/usr/local/bin/sway-run, login screen…) need sudo and are
#     only updated if they changed and you installed them in the first place.

set -u

UPDATE_SH="$(readlink -f "${BASH_SOURCE[0]}")"
REPO="$(cd "$(dirname "$UPDATE_SH")" && pwd)"

# Reuse the installer's helpers and package lists (it doesn't run when sourced)
# shellcheck source=install.sh
source "$REPO/install.sh"

PULL=true PACKAGES=true FULL=false
for arg in "$@"; do
    case "$arg" in
        -y|--yes)       AUTO_YES=true ;;
        -n|--dry-run)   DRY_RUN=true ;;
        --no-pull)      PULL=false ;;
        --no-packages)  PACKAGES=false ;;
        --full)         FULL=true ;;
        -h|--help)      sed -n '2,11p' "$UPDATE_SH" | sed 's/^# \{0,1\}//'; exit 0 ;;
        *)              echo "unknown option: $arg (see --help)"; exit 1 ;;
    esac
done

[[ $EUID -eq 0 ]] && { err "Run as your normal user (sudo is used when needed)."; exit 1; }

UPD_BACKUP="$HOME/.config-backup/update-$(date +%Y%m%d-%H%M%S)"
n_upd=0 n_new=0 n_del=0 n_bak=0 n_sys=0
fonts_changed=false scripts_changed=false
kept=()

# ══════════════════════════════════════════════════════════════════════════════
#  1. Pull
# ══════════════════════════════════════════════════════════════════════════════
banner
detect_distro
$DRY_RUN && warn "DRY RUN: nothing will be changed."

base=""
[[ -s "$STATE_FILE" ]] && base="$(head -n1 "$STATE_FILE")"
if [[ -n "$base" ]] && ! git -C "$REPO" cat-file -e "${base}^{commit}" 2>/dev/null; then
    warn "Last applied commit ${base:0:7} isn't in this repo; comparing every file."
    base=""
fi
$FULL && base=""

if $PULL; then
    step "Pulling the latest version"
    if [[ -n "$(git -C "$REPO" status --porcelain --untracked-files=no)" ]]; then
        warn "The repo has uncommitted changes; skipping git pull (syncing your working copy)."
    elif $DRY_RUN; then
        run git -C "$REPO" pull --ff-only
    else
        self_before="$(sha1sum "$UPDATE_SH" | cut -d' ' -f1)"
        if git -C "$REPO" pull --ff-only; then
            # If update.sh itself changed, continue with the new version
            if [[ "$(sha1sum "$UPDATE_SH" | cut -d' ' -f1)" != "$self_before" ]]; then
                info "update.sh was updated; restarting it"
                exec bash "$UPDATE_SH" --no-pull "$@"
            fi
        else
            warn "git pull failed (offline, or local commits?). Syncing the current checkout."
        fi
    fi
fi

head_rev="$(git -C "$REPO" rev-parse HEAD)"
info "Repo    : ${B}${REPO}${X} @ ${head_rev:0:7}"
if [[ -n "$base" ]]; then info "Applied : ${base:0:7}"; else info "Applied : unknown (first run of update.sh: full compare)"; fi

if [[ -n "$base" && "$base" == "$head_rev" && -z "$(git -C "$REPO" status --porcelain --untracked-files=no)" ]]; then
    ok "Already up to date."
    exit 0
fi

if [[ -n "$base" ]]; then
    step "What's new"
    git -C "$REPO" log --oneline --no-decorate "$base..$head_rev" | sed 's/^/  /'
fi

# ══════════════════════════════════════════════════════════════════════════════
#  2. Map repo paths → where they live on this machine
# ══════════════════════════════════════════════════════════════════════════════
# home_target <repo path>  → absolute path in $HOME, or empty if not synced
home_target() {
    local p="$1" item
    case "$p" in
        .config/sway/config.d/99-local.conf|.config/sway/env|.config/zsh/local.zsh) return ;;
        .zshrc|.zshenv|.bashrc) echo "$HOME/$p"; return ;;
        .local/share/fonts/*|.fonts/*|.local/share/flatpak/overrides/*|Pictures/Wallpapers/*)
            echo "$HOME/$p"; return ;;
        .config/*)
            item="${p#.config/}"; item="${item%%/*}"
            for c in "${CONFIG_ITEMS[@]}"; do
                [[ "$c" == "$item" ]] && { echo "$HOME/$p"; return; }
            done ;;
    esac
}

# sys_target <repo path> → "mode dest" for system files we manage, else empty
sys_target() {
    case "$1" in
        _usr/local/bin/sway-run)                           echo "755 /usr/local/bin/sway-run" ;;
        _usr/share/wayland-sessions/sway-crimson.desktop)  echo "644 /usr/share/wayland-sessions/sway-crimson.desktop" ;;
        Pictures/Wallpapers/crimson.png)                   echo "644 /usr/share/backgrounds/crimson.png" ;;
        _etc/lightdm/lightdm-gtk-greeter.conf)             echo "644 /etc/lightdm/lightdm-gtk-greeter.conf" ;;
        _etc/greetd/config.toml)                           echo "644 /etc/greetd/config.toml" ;;
    esac
}

# Is the base (last applied) version of a repo file identical to this file?
same_as_base() { [[ -n "$base" ]] && git -C "$REPO" show "$base:$1" 2>/dev/null | cmp -s - "$2"; }

# ══════════════════════════════════════════════════════════════════════════════
#  3. Work out the change list
# ══════════════════════════════════════════════════════════════════════════════
changes=()   # "STATUS<TAB>path"
if [[ -n "$base" ]]; then
    mapfile -t changes < <(git -C "$REPO" diff --name-status --no-renames "$base" -- . \
                           | awk -F'\t' '{print substr($1,1,1) "\t" $2}')
else
    # Full compare. Skip files the app itself rewrites (btop saves its whole
    # config on exit), which would always look "edited". They still update
    # when the repo changes them on a later run.
    while IFS= read -r p; do
        case "$p" in .config/btop/btop.conf) continue ;; esac
        changes+=("M"$'\t'"$p")
    done < <(git -C "$REPO" ls-files)
fi

# ══════════════════════════════════════════════════════════════════════════════
#  4. Sync home files
# ══════════════════════════════════════════════════════════════════════════════
step "Syncing your configs"

backup() {  # backup <home file>
    local rel="${1#"$HOME"/}"
    run mkdir -p "$UPD_BACKUP/$(dirname "$rel")"
    run cp -a "$1" "$UPD_BACKUP/$rel"
    n_bak=$((n_bak + 1))
}

for entry in "${changes[@]}"; do
    status="${entry%%$'\t'*}"; path="${entry#*$'\t'}"
    dst="$(home_target "$path")"
    [[ -z "$dst" ]] && continue

    if [[ "$status" == D ]]; then
        [[ -e "$dst" ]] || continue
        # Fonts and wallpapers are yours once installed: dropping them from the
        # repo must never delete them from a machine. Only configs are removed.
        case "$path" in
            .fonts/*|.local/share/fonts/*|Pictures/*) continue ;;
        esac
        if same_as_base "$path" "$dst"; then
            run rm -f -- "$dst"; n_del=$((n_del + 1))
            printf '  %s-%s %s\n' "$R" "$X" "${dst/#$HOME/\~}"
        else
            kept+=("${dst/#$HOME/\~} (removed upstream, but you edited it)")
        fi
        continue
    fi

    src="$REPO/$path"
    [[ -f "$src" ]] || continue
    if [[ -e "$dst" ]] && cmp -s "$src" "$dst"; then continue; fi

    if [[ -e "$dst" ]]; then
        # Back up only if you changed it (or we can't tell: first full run)
        if [[ -z "$base" ]] || ! same_as_base "$path" "$dst"; then
            backup "$dst"
            printf '  %s~%s %s %s(yours backed up)%s\n' "$A" "$X" "${dst/#$HOME/\~}" "$M" "$X"
        else
            printf '  %s~%s %s\n' "$A" "$X" "${dst/#$HOME/\~}"
        fi
        n_upd=$((n_upd + 1))
    else
        printf '  %s+%s %s\n' "$G" "$X" "${dst/#$HOME/\~}"
        n_new=$((n_new + 1))
    fi
    run mkdir -p "$(dirname "$dst")"
    run cp -a "$src" "$dst"

    case "$path" in
        .local/share/fonts/*|.fonts/*) fonts_changed=true ;;
        .config/sway/scripts/*|.config/waybar/scripts/*) scripts_changed=true ;;
    esac
done

(( n_upd + n_new + n_del )) || info "No config changes."

# SwayFX extras live outside config.d; keep the active copy in sync
if sway --version 2>/dev/null | grep -qi swayfx; then
    fx="$HOME/.config/sway/config.d/90-swayfx.conf"
    if ! cmp -s "$REPO/.config/sway/extras/swayfx.conf" "$fx" 2>/dev/null; then
        run cp "$REPO/.config/sway/extras/swayfx.conf" "$fx"; ok "SwayFX extras updated"
    fi
fi

$scripts_changed && run chmod +x "$HOME"/.config/sway/scripts/*.sh "$HOME"/.config/waybar/scripts/*.sh
$fonts_changed && command -v fc-cache >/dev/null && run fc-cache -f >/dev/null && ok "Font cache refreshed"

# ══════════════════════════════════════════════════════════════════════════════
#  5. System files (sudo) — only ones you installed and that changed
# ══════════════════════════════════════════════════════════════════════════════
sys_todo=()
for entry in "${changes[@]}"; do
    status="${entry%%$'\t'*}"; path="${entry#*$'\t'}"
    [[ "$status" == D ]] && continue
    t="$(sys_target "$path")"; [[ -z "$t" ]] && continue
    dst="${t#* }"
    [[ -f "$REPO/$path" ]] || continue
    case "$path" in
        _etc/lightdm/*) [[ -f "$dst.crimson-bak" ]] || grep -qs Crimson "$dst" || continue ;;   # not ours
        _etc/greetd/*)  grep -qs Crimson "$dst" || continue ;;
        Pictures/*)     [[ -f "$dst" ]] || continue ;;
    esac
    if [[ "$path" == _etc/greetd/config.toml ]]; then
        # Compare ignoring the per-machine vt/user lines the installer sets
        diff -q <(grep -vE '^(vt|user) = ' "$REPO/$path") <(grep -vE '^(vt|user) = ' "$dst") >/dev/null && continue
    else
        cmp -s "$REPO/$path" "$dst" && continue
    fi
    sys_todo+=("$path")
done

if (( ${#sys_todo[@]} )); then
    step "System files"
    printf '  %s\n' "${sys_todo[@]}"
    if confirm "Update these system files? Needs sudo." Y; then
        for path in "${sys_todo[@]}"; do
            t="$(sys_target "$path")"; mode="${t%% *}"; dst="${t#* }"
            if [[ "$path" == _etc/greetd/config.toml ]]; then
                vt_line="$(grep -m1 '^vt = ' "$dst")"; user_line="$(grep -m1 '^user = ' "$dst")"
                sys_install "$mode" "$REPO/$path" "$dst"
                [[ -n "$vt_line" ]]   && run sudo sed -i "s/^vt = .*/$vt_line/" "$dst"
                [[ -n "$user_line" ]] && run sudo sed -i "s/^user = .*/$user_line/" "$dst"
            else
                sys_install "$mode" "$REPO/$path" "$dst"
            fi
            n_sys=$((n_sys + 1))
        done
        ok "System files updated"
    fi
fi

# ══════════════════════════════════════════════════════════════════════════════
#  6. Newly added packages
# ══════════════════════════════════════════════════════════════════════════════
pkg_installed() {
    case "$PM" in
        apt)    dpkg-query -W -f='${db:Status-Abbrev}' "$1" 2>/dev/null | grep -q '^ii' ;;
        pacman) pacman -Q "$1" >/dev/null 2>&1 ;;
        dnf|zypper) rpm -q "$1" >/dev/null 2>&1 ;;
        xbps)   xbps-query "$1" >/dev/null 2>&1 ;;
        *)      return 0 ;;
    esac
}

if $PACKAGES; then
    case "$DISTRO_FAMILY" in
        debian) wanted=("${PKGS_DEBIAN[@]}") ;;
        arch)   wanted=("${PKGS_ARCH[@]}") ;;
        fedora) wanted=("${PKGS_FEDORA[@]}") ;;
        suse)   wanted=("${PKGS_SUSE[@]}") ;;
        void)   wanted=("${PKGS_VOID[@]}") ;;
        *)      wanted=() ;;
    esac
    missing=()
    for p in "${wanted[@]}"; do
        pkg_installed "$p" || { pkg_available "$p" && missing+=("$p"); }
    done
    if (( ${#missing[@]} )); then
        step "Packages"
        info "Not installed yet: ${missing[*]}"
        if confirm "Install them? Needs sudo." Y; then
            [[ "$PM" == apt ]] && run sudo apt-get update -qq
            install_list "${missing[@]}"
        fi
    fi
fi

# ══════════════════════════════════════════════════════════════════════════════
#  7. Shell plugins, reload, record
# ══════════════════════════════════════════════════════════════════════════════
if command -v zsh >/dev/null && [[ -d "${XDG_DATA_HOME:-$HOME/.local/share}/zsh/plugins" ]] \
   && confirm "Update zsh plugins too (git pull each)?" Y; then
    run zsh -i -c zplug-update
fi

if [[ -n "${SWAYSOCK:-}" ]] && ! $DRY_RUN; then
    step "Reloading"
    swaymsg reload >/dev/null 2>&1 && ok "Sway reloaded (waybar restarts with it)"
    command -v swaync-client >/dev/null && swaync-client --reload-config --reload-css >/dev/null 2>&1 \
        && ok "Notification center reloaded"
fi

record_installed_commit

step "Done"
printf '  %s~%s %d updated   %s+%s %d new   %s-%s %d removed   %ssys%s %d\n' \
    "$A" "$X" "$n_upd" "$G" "$X" "$n_new" "$R" "$X" "$n_del" "$M" "$X" "$n_sys"
(( n_bak )) && printf '  %s›%s %d of your edited files backed up to %s%s%s\n' "$R" "$X" "$n_bak" "$A" "${UPD_BACKUP/#$HOME/\~}" "$X"
for k in "${kept[@]}"; do printf '  %s›%s kept %s\n' "$R" "$X" "$k"; done
printf '  %s›%s New shell settings apply in new terminals (or run: exec zsh)\n\n' "$R" "$X"
