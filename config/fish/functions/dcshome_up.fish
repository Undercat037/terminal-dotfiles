function dcshome_up
    docker compose -p dcshome -f ~/my-files/my-docker-tools/dcshome/docker-compose.yml up -d
    echo "Web: https://dcshome.share.zrok.io"
end
