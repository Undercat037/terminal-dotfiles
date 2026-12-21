function dcs-git-ssh-setup
    ssh-keygen -t ed25519 -C (git config --global user.email)
    echo ""
    echo "Добавь этот ключ на github.com/settings/keys:"
    echo ""
    cat ~/.ssh/id_ed25519.pub
    echo ""
    read -P "Нажми Enter после добавления ключа на GitHub..." _
    ssh -T git@github.com
    git config --global url."git@github.com:".insteadOf "https://github.com/"
    set_color green
    echo "SSH настроен. Все новые клонированые репо будут через SSH."
    set_color normal
end
