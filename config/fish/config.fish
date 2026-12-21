if status is-interactive
    # ==========
    # Sets
    # ==========

    set -gx EDITOR (which nvim)
    set -gx VISUAL (which nvim)
    set -x PATH /usr/bin/ $PATH
    set --erase --universal fish_key_bindings
    set -x PKG_CONFIG_PATH /usr/local/lib/pkgconfig /usr/local/share/pkgconfig $PKG_CONFIG_PATH
    set -g stell_alive "#ffb31c"
    set -x PATH $HOME/.cargo/bin $PATH
    set -x PATH $ANDROID_NDK_HOME/toolchains/llvm/prebuilt/linux-x86_64/bin $PATH
    set -gx PATH $PATH $HOME/.lmstudio/bin
    set -x XDG_DATA_DIRS /home/deltacat/my-files/Launcher/install/share:/usr/local/share:/usr/share
    set -x PATH /home/deltacat/my-files/Launcher/install/bin $PATH
    set -x PATH /home/deltacat/.local/bin $PATH
    set -x ANDROID_NDK_HOME /opt/android-ndk
    set -x PATH /usr/lib/ccache/bin $PATH
    set -gx CARGO_NET_GIT_FETCH_WITH_CLI true
    set -x TERM xterm-256color
    set -x MSF_DATABASE_CONFIG /home/deltacat/.msf4/database.yml
    set -x PATH /usr/bin/ $PATH

    # ==========
    # Inits
    # ==========
    starship init fish | source
    zoxide init fish | source

    # ==========
    # Abbrs
    # ==========
    abbr catb 'bat --style changes '

    abbr archive 'bsdtar -acf output.tar.zst input'
    abbr unarchive 'bsdtar -zxvf input.tar.zst'

    abbr rcp 'rsync -aHAXxh --info=progress2'
    abbr rmv 'rsync -aHAXxh --remove-source-files --info=progress2'
    #take

    abbr imun-true 'sudo chattr +i'
    abbr imun-false 'sudo chattr -i'

    abbr pip-inst 'pip install --break-system-packages'

    abbr gowall-edit 'gowall convert ~/Pictures/Wallpapers/WALL-NAME -t color-scheme'
    abbr gowall-list 'gowall list'

    abbr code-photo 'freeze src/main.rs ~/myfiles/main-rs.png'

    # ========= FFMPEG ===========
    abbr ffmg-compress "set f file.mkv; set out (string replace -r '\\.[^.]+\$' '' -- \$f)-compress.mp4; ffmpeg -i \$f -c:v av1_nvenc -preset p7 -tune hq -rc vbr -cq 40 -multipass fullres \$out"
    abbr ffmg-convert "set f file.mkv; set out (string replace -r '\\.[^.]+\$' '' -- \$f)-converted.mp4; ffmpeg -i \$f -c:v libx264 -preset medium -crf 20 -c:a aac -b:a 192k \$out"
    abbr ffmg-denoise "set f file.mp4; set out (string replace -r '\\.[^.]+\$' '' -- \$f)-denoised.mp4; ffmpeg -i \$f -vf hqdn3d=4:3:6:4.5 -c:v av1_nvenc -preset p7 -cq 30 -c:a copy \$out"
    abbr ffmg-denoise-strong "set f file.mp4; set out (string replace -r '\\.[^.]+\$' '' -- \$f)-denoised.mp4; ffmpeg -i \$f -vf \"format=yuv420p,deblock=filter=strong:block=4,hqdn3d=6:4:20:30,atadenoise=0.1:0.1:0.3\" -c:v av1_nvenc -preset p7 -cq 28 -c:a copy \$out"
    abbr ffmg-stab "set f file.mp4; set out (string replace -r '\\.[^.]+\$' '' -- \$f)-stab.mp4; set trf (mktemp -u /tmp/vidstab_XXXXXX.trf); ffmpeg -i \$f -vf vidstabdetect=shakiness=5:accuracy=15:result=\$trf -f null -; and ffmpeg -i \$f -vf vidstabtransform=input=\$trf:zoom=0:smoothing=10,unsharp=5:5:0.8:3:3:0.4 -c:v av1_nvenc -preset p7 -cq 30 -c:a copy \$out; rm -f \$trf"
    abbr ffmg-extract-audio "set f file.mp4; set out (string replace -r '\\.[^.]+\$' '' -- \$f).ogg; ffmpeg -i \$f -vn -c:a libvorbis -q:a 6 \$out"
    abbr ffmg-extract-frames "set f file.mp4; set dir (string replace -r '\\.[^.]+\$' '' -- \$f)_frames; mkdir -p \$dir; ffmpeg -i \$f -vf fps=1 \$dir/frame_%04d.png"
    abbr ffmg-gif "set f file.mp4; set out (string replace -r '\\.[^.]+\$' '' -- \$f).gif; ffmpeg -i \$f -vf \"fps=15,scale=480:-1:flags=lanczos,split[s0][s1];[s0]palettegen[p];[s1][p]paletteuse\" -loop 0 \$out"
    abbr ffmg-trim "set f file.mp4; set out (string replace -r '\\.[^.]+\$' '' -- \$f)-trim.mp4; ffmpeg -ss 00:00:10 -to 00:00:30 -i \$f -c copy \$out"
    abbr ffmg-realistic "set f file.mkv; set out (string replace -r '\\.[^.]+\$' '' -- \$f)-realistic.mkv; ffmpeg -i \$f -vf \"hqdn3d=2:1.5:3:2.5,unsharp=5:5:0.8:5:5:0.4,deband=1thr=0.02:2thr=0.02:3thr=0.02:4thr=0.02,eq=contrast=1.03:saturation=1.1:gamma=1.05\" -c:v av1_nvenc -preset p7 -tune hq -rc vbr -cq 15 -b:v 0 -spatial-aq 1 -temporal-aq 1 -rc-lookahead 32 -multipass 2 -c:a copy \$out"
    abbr ffmg-realistic-mirror "set f file.mkv; set out (string replace -r '\\.[^.]+\$' '' -- \$f)-realistic-mirror.mkv; ffmpeg -i \$f -vf \"hqdn3d=2:1.5:3:2.5,unsharp=5:5:0.8:5:5:0.4,deband=1thr=0.02:2thr=0.02:3thr=0.02:4thr=0.02,hflip,eq=contrast=1.03:saturation=1.1:gamma=1.05\" -c:v av1_nvenc -preset p7 -tune hq -rc vbr -cq 15 -b:v 0 -spatial-aq 1 -temporal-aq 1 -rc-lookahead 32 -multipass 2 -c:a copy \$out"

    # === for debian ===
    abbr at 'sudo apt install'

    abbr execute "sudo pkill -9"

    abbr own 'sudo chown -R $USER:$USER ~/file'

    # === Gentoo ===
    abbr gto-overlay-repos 'sudo nano /etc/portage/repos.conf/eselect-repo.conf '
    abbr gto-overlay-list 'sudo eselect repository list'
    abbr gto-overlay-enbl 'sudo eselect repository enable name'
    abbr gto-overlay-update 'sudo emaint sync -A'
    abbr gto-unmask-edit 'sudo nano /etc/portage/package.accept_keywords/misc'
    abbr gto-unmask 'echo "category/package ~amd64" | sudo tee -a /etc/portage/package.accept_keywords/misc'
    abbr gto-pkg-use-edit 'sudo nano /etc/portage/package.use/misc'
    abbr gto-pkg-use "echo 'category/package flag' | sudo tee -a /etc/portage/package.use/misc"
    abbr gto-world 'sudo emerge --ask --newuse --deep @world'
    abbr gto-clean 'sudo emerge --ask --depclean'
    abbr gto-USE 'sudo nano /etc/portage/make.conf'
    abbr gto-aply-sett 'sudo dispatch-conf'
    abbr gto-world-list 'cat /var/lib/portage/world'

    abbr ytdlp-best 'yt-dlp -S "res,height" -f "bv+ba[language=ru]" --remux-video mkv "URL"'

    # ==== git ====
    #gt
    abbr gt-init 'git init'
    abbr gt-status 'git status'
    abbr gt-add-all 'git add .'
    abbr gt-commit 'git commit -m "Commit_Name"'
    abbr gt-push 'git push origin --follow-tags '
    abbr gt-pull 'git pull'
    abbr gt-log 'git log --oneline --graph'
    #abbr gt-setup 
    abbr gt-fastcommit 'git add .; git commit -m "fastCommit"; git push origin --follow-tags '
    #dcs-git-ssh-setup
    abbr gt-fastcommit-tag 'git add .; git commit -m "1.23.0"; git tag -a v1.23.0 -m "1.23.0"; git push origin --follow-tags'

    # AUR / makepkg
    #aur
    abbr aur-clone 'git clone ssh://aur@aur.archlinux.org/'
    abbr aur-push 'updpkgsums; makepkg --printsrcinfo > .SRCINFO; git add PKGBUILD .SRCINFO; git commit -m "$(grep pkgver PKGBUILD | head -1 | cut -d= -f2) update"; git push'
    abbr aur-build 'makepkg -si'
    abbr aur-check 'namcap PKGBUILD'
    abbr aur-srcinfo 'makepkg --printsrcinfo > .SRCINFO'

    # === journalctl ===
    abbr jlog 'journalctl -b 0 | tee ~/last-session.log'
    abbr jlog-prev 'journalctl -b -1 | tee ~/last-session-prev.log'
    abbr jlog-err 'journalctl -b 0 -p err | tee ~/last-session-errors.log'
    abbr jlog-prev-err 'journalctl -b -1 -p err | tee ~/last-session-prev-errors.log'

    abbr trim 'sudo fstrim -av'

    # ==========
    # Aliases
    # ==========
    alias ..="cd .."
    alias ...="cd ../.."
    alias ....="cd ../../.."
    alias .....="cd ../../../.."
    alias ......="cd ../../../../.."

    alias networkm-restart='sudo systemctl restart NetworkManager'

    alias orbot="proxychains4 -q"

    alias dl="cd ~/Downloads"
    alias doc="cd ~/Documents"
    alias dt="cd ~/Desktop"
    alias gt="cd ~/my-files/my-git-repos"
    alias aur="cd ~/my-files/my-aur-repos"

    alias reload="source ~/.config/fish/config.fish"

    #searx_up
    #searx_down

    alias ls='eza -al --color=always --group-directories-first --icons=always' # preferred listing
    alias lsz='eza -al --color=always --total-size --group-directories-first --icons=always' # include file size
    alias lsa='eza -a --color=always --group-directories-first --icons=always' # all files and dirs
    alias lsl='eza -l --color=always --group-directories-first --icons=always' # long format
    alias lst='eza -aT --color=always --group-directories-first --icons=always' # tree listing
    alias lsd='eza -ald --color=always --group-directories-first --icons=always .*' # show only dotfiles

    alias grep='ugrep'
    alias egrep='ugrep -E'
    alias fgrep='ugrep -f'

    alias mir-arch='sudo reflector -f 30 -l 30 --number 10 --verbose --save /etc/pacman.d/mirrorlist'
    alias mir-blac='sudo reflector -f 30 -l 30 --number 10 --verbose --save /etc/pacman.d/blackarch-mirrorlist'
    alias mir-chao='sudo reflector -f 30 -l 30 --number 10 --verbose --save /etc/pacman.d/chaotic-mirrorlist'
    alias mir-cach='sudo reflector -f 30 -l 30 --number 10 --verbose --save /etc/pacman.d/cachyos-mirrorlist'
    alias mir-cach3='sudo reflector -f 30 -l 30 --number 10 --verbose --save /etc/pacman.d/cachyos-v3-mirrorlist'
    alias mir-cach4='sudo reflector -f 30 -l 30 --number 10 --verbose --save /etc/pacman.d/cachyos-v4-mirrorlist'

    alias please='sudo'

    alias rm-full='ls && read -P "Filename: " RMFILE && test -f $RMFILE && dd if=/dev/urandom of=$RMFILE bs=(stat -c%s $RMFILE) count=1 conv=notrunc status=progress && rm -rfi $RMFILE'

    alias ffo='fastfetch'
    alias ff='fastfetch --logo-type file --logo ~/.config/fastfetch/templates/arch.txt'
    alias ffh='fastfetch --logo ~/.config/fastfetch/hypr.png --logo-type kitty --logo-width 45 --logo-height 35'
    alias ffhg='fastfetch --logo ~/.config/fastfetch/hypr-gruvbox.png --logo-type kitty --logo-width 45 --logo-height 35'
    alias ffm='fastfetch --logo ~/.config/fastfetch/myst.png --logo-type kitty --logo-width 50 --logo-height 25'
    alias ffnya='fastfetch --logo ~/.config/fastfetch/nyarch.png --logo-type kitty --logo-width 50 --logo-height 25'
    alias ffhornet='fastfetch --logo ~/.config/fastfetch/hornet-ff.png --logo-type kitty --logo-width 49 --logo-height 21'

    alias ffc='fastfetch --logo-type file --logo ~/.config/fastfetch/templates/cake.txt --logo-color-1 "$stell_alive"'
    alias ffn='fastfetch --logo-type file --logo ~/.config/fastfetch/templates/nuke.txt --logo-color-1 "$stell_alive"'
    alias ffcam='fastfetch --logo-type file --logo ~/.config/fastfetch/templates/camera.txt --logo-color-1 "$stell_alive"'
    alias ffs='fastfetch --logo-type file --logo ~/.config/fastfetch/templates/sience.txt --logo-color-1 "$stell_alive"'
    alias fffire='fastfetch --logo-type file --logo ~/.config/fastfetch/templates/fire.txt --logo-color-1 "$stell_alive"'
    alias ffap='fastfetch --logo-type file --logo ~/.config/fastfetch/templates/aperture.txt --logo-color-1 "$stell_alive"'
    alias ffmesa='fastfetch --logo-type file --logo ~/.config/fastfetch/templates/blackmesa.txt --logo-color-1 "$stell_alive"'
    alias ffkaboom='fastfetch --logo-type file --logo ~/.config/fastfetch/templates/kaboom.txt --logo-color-1 "$stell_alive"'
    alias ffbh='fastfetch --logo-type file --logo ~/.config/fastfetch/templates/broken-heart.txt --logo-color-1 "$stell_alive"'

    alias netorbit='sudo ~/.local/bin/netorbit --violet'

    alias neo='neo-matrix -D -S 13 -f 240 -F -M 1 --colormode=256'
    alias bonsai='rbonsai -li'
    alias quarium='asciiquarium'
    alias rick='curl ascii.live/rick'
    alias map='telnet mapscii.me'
    alias tetris-sand='setrixtui'

    # =========================
    #  DeltaCat Scripts block
    # =========================
    alias dcs-makepkg-edit='nvim ~/.config/pacman/makepkg.conf'

    alias dcs-health-analyze='sudo echo "=== БАТАРЕЯ ===" && upower -i /org/freedesktop/UPower/devices/battery_BAT1 | rg "capacity|energy-full" && echo "=== SSD nvme0n1 ===" && sudo smartctl -a /dev/nvme0n1 | rg "Percentage Used|Available Spare|Data Units Written" && echo "=== SSD nvme1n1 ===" && sudo smartctl -a /dev/nvme1n1 | rg "Percentage Used|Available Spare|Data Units Written"'
    alias dcs-btrfs-balance='sudo btrfs balance start -dusage=85 / '

    alias dcs-grub-edit='sudo nvim /etc/default/grub'
    alias dcs-grub-upgrade='sudo grub-mkconfig -o /boot/grub/grub.cfg'
    alias dcs-grub-cmdline='cat /etc/default/grub | grep "GRUB_CMDLINE_LINUX_DEFAULT" '

    alias dcs-dracut-edit='sudo nano /etc/dracut.conf.d/myflags.conf'
    alias dcs-dracut-conf='cat /etc/dracut.conf.d/myflags.conf'

    alias dcs-nvmodprobe-edit='sudo nano /etc/modprobe.d/nvidia.conf'
    alias dcs-nvmodprobe-conf='cat /etc/modprobe.d/nvidia.conf'

    alias dcs-fish-edit='nano ~/.config/fish/config.fish'
    alias dcs-fish-editv='nvim ~/.config/fish/config.fish'

    alias dcs-pacman-edit='sudo nano /etc/pacman.conf'
    alias dcs-pacman-clear='sudo rm -rf /var/cache/pacman/pkg/*'
    alias dcs-pacman-unlock='sudo rm -rf /var/lib/pacman/db.lck'

    alias dcs-dependencies-setup='sudo pacman -Syy --needed eza ugrep fastfetch matugen bat starship rate-mirrors reflector dracut grub smartmontools upower plocate libsecret'
    alias dcs-folders-setup='mkdir -p ~/Pictures ~/Videos ~/Music ~/Documents ~/Downloads ~/Desktop ~/Games ~/my-files/my-git-repos ~/my-files/Scripts ~/logs'

    alias dcs-rf-unblock='sudo rfkill unblock 1'

    alias dcs-hashcat-restore='sudo find /root/.local/share/hashcat/sessions/ -name "*.restore" && read -P "Session name: " SESSIONHC && sudo hashcat --session $SESSIONHC --restore'
    alias dcs-hashcat-passwd='ls && read -P "Filename: " HASHNAME && sudo hashcat -m 22000 $HASHNAME --show --potfile-path /root/.local/share/hashcat/hashcat.potfile'
    alias dcs-hashcat-passcheck='sudo cat /root/.local/share/hashcat/hashcat.potfile'
    alias dcs-hashcat-watching='sudo watch -n 5 bat --style header,snip,changes /root/.local/share/hashcat/hashcat.potfile'

    abbr dcs-mon-start 'sudo airmon-ng start wlan0'
    abbr dcs-mon-stop 'sudo airmon-ng stop wlan0mon'

    alias dcs-rust-setup='sudo pacman -S rustup rust-src cargo-ndk android-ndk && rustup default stable && rustup target add aarch64-linux-android'
    alias dcs-rustbookua-setup='cargo install mdbook; git clone https://github.com/rust-lang-ua/rustbook_ukrainian ~/my-files/rustbook_ukrainian && cd ~/my-files/rustbook_ukrainian && mdbook build'
    alias dcs-rustbookua='cd ~/my-files/rustbook_ukrainian && mdbook serve --open'
    alias dcs-rust-aarch-build-rel='cargo ndk -t aarch64-linux-android build --release'
    alias dcs-rust-aarch-build='cargo ndk -t aarch64-linux-android build'

    # =========================
    #  DeltaCat Scripts Ports
    # =========================
    # Реалізація через функції — vin в functions/ (auto-load fish)
    # dcs-dracut-rebuild - v2 працює ідеально

    # dcs-garuda-update - v1.6
    alias dcs-garuda-update-aur='dcs-garuda-update --aur'
    alias dcs-garuda-update-skip-mirror='dcs-garuda-update --skip-mirrorlist'

    # emerge - Своя реалізація portage з використанням fosskers/alpm крейту    (https://github.com/Undercat037/aura-emerge)
end

# Added by LM Studio CLI (lms)
set -gx PATH $PATH /home/deltacat/.lmstudio/bin
# End of LM Studio CLI section
