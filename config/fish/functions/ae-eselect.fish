function ae-eselect
    rm -f ae-eselect.tar
    tar --exclude=target --exclude=.git -acf ae-eselect.tar ae-eselect
end
