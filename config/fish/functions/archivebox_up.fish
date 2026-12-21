function archivebox_up
    docker compose -p archivebox -f ~/my-files/my-docker-tools/archivebox/docker-compose.yml up -d
    echo "Web: https://dcsarchive.share.zrok.io"
    echo "Admin: https://dcsarchive.share.zrok.io/admin/"
end
