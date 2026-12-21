function searx_up
    docker compose -p searxng -f ~/my-files/my-docker-tools/searxng/docker-compose.yml up -d
    echo "Web: https://dcssearxng.share.zrok.io"
end
