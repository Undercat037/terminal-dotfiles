function forge_up
    docker compose -p forge -f ~/my-files/my-docker-tools/forgejo/docker-compose.yaml up -d
    echo "Web: https://dcsforge.share.zrok.io"
    echo "SSH: git@dcs-forge.tailca0333.ts.net"
end
