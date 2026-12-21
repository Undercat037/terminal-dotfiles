function v4l2loopback-restart
    sudo modprobe -r v4l2loopback
    sudo modprobe v4l2loopback
end
