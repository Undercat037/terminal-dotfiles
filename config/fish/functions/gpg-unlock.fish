function gpg-unlock --description "Kill hung GPG processes and remove stale lock files"
    # kill all GPG proc
    pkill -9 gpg-agent 2>/dev/null
    pkill -9 gpg 2>/dev/null
    pkill -9 dirmngr 2>/dev/null
    pkill -9 scdaemon 2>/dev/null

    # delete stale lock-files
    rm -f ~/.gnupg/*.lock 2>/dev/null
    rm -f ~/.gnupg/public-keys.d/*.lock 2>/dev/null
    rm -f ~/.gnupg/*.gpg.lock 2>/dev/null
    rm -f /run/user/(id -u)/gnupg/S.* 2>/dev/null

    echo "GPG locks cleaned"
end
