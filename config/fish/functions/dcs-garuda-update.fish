# ==================================
# dcs-garuda-update
# Port: /usr/bin/garuda-update + main-update + update-helper-scripts
# ==================================
function dcs-garuda-update --description "Portable pacman system updater"

    # ── Флаги ────────────────────────────────────────────────────────────────
    set -l do_aur 0
    set -l skip_mirror 0
    set -l extra_opts
    set -l _errors
    set -l _warnings

    # Переменные статусов (теперь объявлены на уровне всей функции)
    set -l dracut_exit 0
    set -l grub_exit 0
    set -l locale_exit 0

    for arg in $argv
        switch $arg
            case -a --aur
                set do_aur 1
            case --skip-mirrorlist
                set skip_mirror 1
            case -h --help help
                set_color yellow
                echo "dcs-garuda-update — portable system updater"
                set_color normal
                echo ""
                echo "  -a, --aur             Update AUR packages (paru/yay)"
                echo "  --skip-mirrorlist     Skip mirrorlist refresh"
                echo "  -h, --help            This help"
                echo ""
                echo "  Aliases: dcs-update  dcs-update-aur  dcs-update-skip-mirror"
                return 0
            case --
            case '*'
                set -a extra_opts $arg
        end
    end

    # ── Эскалация прав ───────────────────────────────────────────────────────
    if test (id -u) -ne 0
        set -l rerun
        test $do_aur -eq 1; and set -a rerun --aur
        test $skip_mirror -eq 1; and set -a rerun --skip-mirrorlist
        set -a rerun $extra_opts
        sudo fish -c "source ~/.config/fish/config.fish; dcs-garuda-update $rerun"
        return $status
    end

    # ── Снапшот-проверка ─────────────────────────────────────────────────────
    if grep -qE 'subvol=@/.snapshots/[0-9]+/snapshot' /proc/cmdline 2>/dev/null
        and not set -q GARUDA_SNAPSHOT_PACMAN
        set_color red
        echo "Error: booted into snapshot. Restore it before updating."
        echo "  Override: GARUDA_SNAPSHOT_PACMAN=1 dcs-garuda-update"
        set_color normal
        return 1
    end

    # ── Лог ──────────────────────────────────────────────────────────────────
    set -l logfile /var/log/dcs-update.log
    mkdir -p (dirname $logfile) 2>/dev/null
    echo "" >>$logfile
    echo ">-<->-< dcs-garuda-update "(date +"%Y-%m-%d %R %Z") >>$logfile 2>/dev/null

    # ── Mirrorlist ────────────────────────────────────────────────────────────
    set -l db_flag -y

    if test $skip_mirror -eq 0
        if command -q rate-mirrors
            set_color yellow
            echo ""
            echo "--> Refreshing mirrorlist (rate-mirrors)... 🍵"
            set_color normal
            set -l tmp (mktemp)
            if rate-mirrors --allow-root --save=$tmp arch --max-delay=21600 >/dev/null 2>&1
                set -l cnt (grep -Ec "^Server *= *" $tmp 2>/dev/null; or echo 0)
                if test "$cnt" -ge 10
                    install -m644 $tmp /etc/pacman.d/mirrorlist
                    set db_flag -yy
                    set_color green
                    echo "  Mirrorlist updated ($cnt mirrors)."
                    set_color normal
                else
                    set -a _warnings "Mirrorlist too short ($cnt mirrors) — skipped"
                    set_color yellow
                    echo "  Too short ($cnt mirrors), skipped."
                    set_color normal
                end
            else
                set -a _warnings "rate-mirrors failed — mirrorlist not updated"
                set_color yellow
                echo "  rate-mirrors failed."
                set_color normal
            end
            rm -f $tmp

        else if command -q reflector
            set_color yellow
            echo ""
            echo "--> Refreshing mirrorlist (reflector)... 🍵"
            set_color normal
            set -l tmp (mktemp)
            if reflector --latest 10 --age 2 --fastest 10 --protocol https --sort rate --save $tmp 2>/dev/null
                set -l cnt (grep -Ec "^Server *= *" $tmp 2>/dev/null; or echo 0)
                if test "$cnt" -ge 5
                    install -m644 $tmp /etc/pacman.d/mirrorlist
                    set db_flag -yy
                    set_color green
                    echo "  Mirrorlist updated ($cnt mirrors)."
                    set_color normal
                else
                    set -a _warnings "Mirrorlist too short ($cnt mirrors) — skipped"
                    set_color yellow
                    echo "  Too short ($cnt mirrors), skipped."
                    set_color normal
                end
            else
                set -a _warnings "reflector failed — mirrorlist not updated"
                set_color yellow
                echo "  reflector failed."
                set_color normal
            end
            rm -f $tmp
        else
            set -a _warnings "No mirrorlist tool found (rate-mirrors / reflector)"
        end
        echo ""
    end

    # ── Pre-update: кейринги ──────────────────────────────────────────────────
    set -l keyrings archlinux-keyring
    if test -f /etc/pacman.d/chaotic-mirrorlist
        set -a keyrings chaotic-keyring
    end
    if pacman -Qq blackarch-keyring >/dev/null 2>&1
        set -a keyrings blackarch-keyring
    end

    set -l keyring_updates (pacman -Qu $keyrings 2>/dev/null)
    if test -n "$keyring_updates"
        set_color yellow
        echo "--> Updating keyrings first..."
        set_color normal
        set -l keyring_exit 0
        SNAP_PAC_SKIP=y SKIP_AUTOSNAP='' pacman -S --needed --noconfirm $keyrings
        or set keyring_exit $status
        if test $keyring_exit -ne 0
            set -a _warnings "Keyring update failed (exit $keyring_exit) — continuing anyway"
        else
            set db_flag -yy
        end
        echo ""
    end

    # ── Сборка аргументов pacman ──────────────────────────────────────────────
    set -l pacman_bin pacman
    set -q PACMAN_EXE; and set pacman_bin $PACMAN_EXE

    set -l pacman_args -Su $db_flag --noconfirm
    for o in $extra_opts
        set -a pacman_args $o
    end

    # ── Обновление пакетов через Pacman ───────────────────────────────────────
    set_color yellow
    echo "--> $pacman_bin $pacman_args"
    set_color normal
    echo ""

    set -l pacman_exit 0
    $pacman_bin $pacman_args
    or set pacman_exit $status

    if test $pacman_exit -ne 0
        set -a _errors "pacman exited with code $pacman_exit"
        set_color red
        echo "pacman failed (exit $pacman_exit)."
        set_color normal
    end

    # ── AUR ───────────────────────────────────────────────────────────────────
    set -l aur_exit 0
    if test $do_aur -eq 1
        set -l real_uid $SUDO_UID
        test -z "$real_uid"; and test -n "$SUDO_USER"
        and set real_uid (id -u $SUDO_USER 2>/dev/null)

        if test -x /usr/bin/paru; and test -n "$real_uid"
            set_color yellow
            echo ""
            echo "--> Updating AUR (paru).."
            set_color normal
            sudo -u "#$real_uid" paru -Sua
            or begin
                set aur_exit $status
                set -a _errors "paru exited with code $aur_exit"
            end
        else if test -x /usr/bin/yay; and test -n "$real_uid"
            set_color yellow
            echo ""
            echo "--> Updating AUR (yay).."
            set_color normal
            sudo -u "#$real_uid" yay -Sua
            or begin
                set aur_exit $status
                set -a _errors "yay exited with code $aur_exit"
            end
        else
            set -a _warnings "--aur: no AUR helper found (paru/yay)"
            set_color yellow
            echo "--> --aur: no AUR helper found ❌"
            set_color normal
        end
    end

    # ── DKMS rebuild ─────────────────────────────────────────────────────────
    set -l dkms_exit 0
    if command -q dkms
        set -l dkms_failed 0
        set -l dkms_ran 0
        for kdir in /usr/lib/modules/*/pkgbase
            set -l kver (string replace -r '.*/modules/([^/]+)/pkgbase' '$1' $kdir)
            if not pacman -Qqo $kdir >/dev/null 2>&1
                continue
            end
            if not test -d /usr/lib/modules/$kver/build
                set_color yellow
                echo "  DKMS: skipping $kver — headers not found"
                set_color normal
                continue
            end
            set -l modules_for_kver (dkms status -k $kver 2>/dev/null | grep -v '^$')
            if test -z "$modules_for_kver"
                set_color cyan
                echo "  DKMS: no modules for $kver, skipping"
                set_color normal
                continue
            end
            set dkms_ran 1
            set_color yellow
            echo ""
            echo "--> Rebuilding DKMS modules for $kver..."
            set_color normal
            for mod_line in $modules_for_kver
                set -l mod_ver (string replace -r ',.*' '' $mod_line | string trim)
                set_color cyan
                echo "  -> $mod_ver ($kver)"
                set_color normal
                dkms install $mod_ver -k $kver
                or set dkms_failed 1
            end
            depmod -a $kver
        end
        if test $dkms_ran -eq 0
            set_color cyan
            echo ""
            echo "--> DKMS: no modules or headers found, skipping."
            set_color normal
        end
        if test $dkms_failed -eq 1
            set dkms_exit 1
            set -a _errors "dkms install failed for one or more modules"
        end
    end

    # ── Rebuild initramfs (Dracut) ─────────────────────────────────────────────
    if command -q dracut
        set_color yellow
        echo ""
        echo "--> Rebuilding initramfs..."
        set_color normal
        dcs-dracut-rebuild
        set dracut_exit $status
        if test $dracut_exit -ne 0
            set -a _errors "dracut failed with code $dracut_exit"
        end
    end

    # ── Update GRUB configuration ─────────────────────────────────────────────
    if command -q grub-mkconfig; and test -f /boot/grub/grub.cfg
        set_color yellow
        echo ""
        echo "--> Updating GRUB configuration..."
        set_color normal
        sudo grub-mkconfig -o /boot/grub/grub.cfg
        set grub_exit $status
        if test $grub_exit -ne 0
            set -a _errors "grub-mkconfig exited with code $grub_exit"
        end
    end

    # ── Locale rebuild ────────────────────────────────────────────────────────
    if command -q locale-gen; and test -f /etc/locale.gen
        set_color yellow
        echo ""
        echo "--> Regenerating locales..."
        set_color normal
        locale-gen
        or begin
            set locale_exit $status
            set -a _errors "locale-gen failed (exit $locale_exit)"
        end
    end

    # ── ФИНАЛЬНЫЙ ОТЧЕТ (Генерация вывода) ─────────────────────────────────────
    echo ""
    echo "━━━━━━━━━━━━━━━━ СТАТУС ОБНОВЛЕНИЯ ━━━━━━━━━━━━━━━━"

    # Вывод статуса pacman
    if test $pacman_exit -eq 0
        echo "    ✔ pacman system update"
    else
        set_color red
        echo "    ✘ pacman $pacman_args  (exit $pacman_exit)"
        set_color normal
    end

    # Вывод статуса AUR
    if test $do_aur -eq 1
        if test $aur_exit -eq 0
            echo "    ✔ AUR update"
        else
            set_color red
            echo "    ✘ AUR update (exit $aur_exit)"
            set_color normal
        end
    end

    # Вывод статуса DKMS
    if command -q dkms
        set -l _has_dkms_mods (dkms status 2>/dev/null | grep -c .)
        if test -n "$_has_dkms_mods"
            if test $dkms_exit -eq 0
                echo "    ✔ DKMS rebuild"
            else
                set_color red
                echo "    ✘ DKMS rebuild (exit $dkms_exit)"
                set_color normal
            end
        end
    end

    # Вывод статуса локалей
    if command -q locale-gen; and test -f /etc/locale.gen
        if test $locale_exit -eq 0
            echo "    ✔ locale-gen"
        else
            set_color red
            echo "    ✘ locale-gen (exit $locale_exit)"
            set_color normal
        end
    end

    # Вывод статуса Dracut
    if command -q dracut
        if test $dracut_exit -eq 0
            echo "    ✔ initramfs rebuild"
        else
            set_color red
            echo "    ✘ initramfs rebuild (exit $dracut_exit)"
            set_color normal
        end
    end

    # Вывод статуса GRUB
    if command -q grub-mkconfig; and test -f /boot/grub/grub.cfg
        if test $grub_exit -eq 0
            echo "    ✔ grub-mkconfig"
        else
            set_color red
            echo "    ✘ grub-mkconfig (exit $grub_exit)"
            set_color normal
        end
    end

    # Вывод предупреждений (Warnings)
    if test (count $_warnings) -gt 0
        echo ""
        set_color yellow
        echo "  Warnings:"
        set_color normal
        for w in $_warnings
            echo "    ⚠ $w"
        end
    end

    # Вывод ошибок (Errors) и подсказок (Fixes)
    if test (count $_errors) -gt 0
        echo ""
        set_color red
        echo "  Errors:"
        set_color normal
        for e in $_errors
            echo "    ✘ $e"
        end
        echo ""
        set_color yellow
        echo "  Fixes:"
        set_color normal
        for e in $_errors
            switch $e
                case "pacman exited*"
                    echo "    • sudo pacman -Sc && dcs-garuda-update   — clear cache, retry"
                    echo "    • sudo pacman-key --refresh-keys          — keyring issues"
                    echo "    • dcs-garuda-update --skip-mirrorlist     — skip mirror refresh"
                    echo "    • sudo pacman -Syuu                       — allow downgrades"
                case "paru*" "yay*"
                    echo "    • paru -Sua  /  yay -Sua"
                case "dkms install*"
                    echo "    • dkms status                        — check module state"
                    echo "    • sudo dkms install <mod>/<ver> -k <kver>  — retry specific module"
                    echo "    • sudo pacman -S linux-headers        — missing headers?"
                case "locale-gen*"
                    echo "    • sudo locale-gen                    — retry"
                    echo "    • check /etc/locale.gen for enabled locales"
                case "dcs-dracut-rebuild*" "dracut failed*"
                    echo "    • sudo dcs-dracut-rebuild"
                    echo "    • Check boot partition: ls /boot/ /boot/efi/"
                case "grub-mkconfig*"
                    echo "    • sudo grub-mkconfig -o /boot/grub/grub.cfg"
                    echo "    • sudo dcs-grub-upgrade"
            end
        end
    end

    echo ""
    echo "  Log: $logfile"
    echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
    echo ""

    test (count $_errors) -eq 0
end
