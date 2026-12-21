function ae-source
    rm -f ae-source.tar
    tar --exclude=target --exclude=.git -acf ae-source.tar aura-emerge
end
