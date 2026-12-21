function ae-projects
    rm -f ae-projects.tar
    tar --exclude=.git -acf ae-projects.tar undercat037.github.io
end
