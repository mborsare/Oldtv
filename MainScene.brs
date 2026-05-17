cat > components/MainScene.brs <<'EOF'
sub init()
    m.video = m.top.findNode("video")
    m.black = m.top.findNode("black")
    m.channelBug = m.top.findNode("channelBug")

    m.baseUrl = "http://192.168.50.51:8090"
    m.channelPath = "/looney/index.m3u8"

    m.top.setFocus(true)

    playChannel()
end sub

sub playChannel()
    content = CreateObject("roSGNode", "ContentNode")
    content.url = m.baseUrl + m.channelPath
    content.streamFormat = "hls"
    content.title = "Old TV"
    content.live = true

    m.video.content = content
    m.video.control = "play"

    m.black.opacity = 0
    m.channelBug.text = "CH 03  OLD TV"
end sub

function onKeyEvent(key as string, press as boolean) as boolean
    if press = false then return false

    if key = "OK"
        m.channelBug.opacity = 1
        return true
    else if key = "back"
        m.video.control = "stop"
        return false
    end if

    return false
end function
EOF
