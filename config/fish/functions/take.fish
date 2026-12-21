function take
    sudo setfacl -R -m u:$USER:rwx $argv
    sudo setfacl -R -d -m u:$USER:rwx $argv
end
