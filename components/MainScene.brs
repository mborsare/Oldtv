sub init()
    m.bg = m.top.findNode("bg")
    m.video = m.top.findNode("video")
    m.flash = m.top.findNode("flash")
    m.status = m.top.findNode("status")

    m.bootFlashTimer = m.top.findNode("bootFlashTimer")
    m.bootHoldTimer = m.top.findNode("bootHoldTimer")
    m.bugTimer = m.top.findNode("bugTimer")
    m.sleepTimer = m.top.findNode("sleepTimer")

    m.bootFlashTimer.observeField("fire", "onBootFlashDone")
    m.bootHoldTimer.observeField("fire", "onBootHoldDone")
    m.bugTimer.observeField("fire", "onBugDone")
    m.sleepTimer.observeField("fire", "onSleepDone")

    m.video.observeField("state", "onVideoState")
    m.video.observeField("errorMsg", "onVideoError")

    m.baseUrl = "http://192.168.50.51:8090"
    m.streamPath = "/Prime/index.m3u8"

    m.sleepOptions = [0, 30, 60, 90]
    m.sleepIndex = 0
    m.sleepMinutes = 0

    m.top.setFocus(true)

    bootTv()
end sub

sub bootTv()
    m.bg.opacity = 1
    m.flash.opacity = 1
    m.status.opacity = 1
    m.status.text = "OLD TV"

    m.bootFlashTimer.control = "start"
end sub

sub onBootFlashDone()
    m.flash.opacity = 0
    m.status.text = "SIGNAL"
    m.bootHoldTimer.control = "start"
end sub

sub onBootHoldDone()
    tunePrimeTv()
end sub

sub tunePrimeTv()
    url = m.baseUrl + m.streamPath

    content = CreateObject("roSGNode", "ContentNode")
    content.url = url
    content.streamFormat = "hls"
    content.title = ""
    content.live = true

    m.video.content = content
    m.video.control = "play"

    showBug()
end sub

sub showBug()
    m.status.opacity = 1

    if m.sleepMinutes > 0
        m.status.text = "CH 03  PRIMETV" + chr(10) + "SLEEP " + m.sleepMinutes.toStr() + " MIN"
    else
        m.status.text = "CH 03  PRIMETV"
    end if

    m.bugTimer.control = "stop"
    m.bugTimer.control = "start"
end sub

sub setSleepTimer()
    m.sleepTimer.control = "stop"

    if m.sleepMinutes > 0
        m.sleepTimer.duration = m.sleepMinutes * 60
        m.sleepTimer.control = "start"
        m.status.opacity = 1
        m.status.text = "SLEEP " + m.sleepMinutes.toStr() + " MIN"
    else
        m.status.opacity = 1
        m.status.text = "SLEEP OFF"
    end if

    m.bugTimer.control = "stop"
    m.bugTimer.control = "start"
end sub

sub cycleSleepTimerForward()
    m.sleepIndex = (m.sleepIndex + 1) mod m.sleepOptions.count()
    m.sleepMinutes = m.sleepOptions[m.sleepIndex]

    setSleepTimer()
end sub

sub cycleSleepTimerBack()
    m.sleepIndex = (m.sleepIndex - 1 + m.sleepOptions.count()) mod m.sleepOptions.count()
    m.sleepMinutes = m.sleepOptions[m.sleepIndex]

    setSleepTimer()
end sub

sub onSleepDone()
    m.video.control = "stop"
    m.bg.opacity = 1
    m.flash.opacity = 0
    m.status.opacity = 1
    m.status.text = "GOODNIGHT"
end sub

sub onBugDone()
    if m.video.state = "playing"
        m.status.opacity = 0
    end if
end sub

sub onVideoState()
    if m.video.state = "playing"
        m.bg.opacity = 0
    else if m.video.state = "error"
        m.status.opacity = 1
        m.status.text = "VIDEO ERROR"
    end if
end sub

sub onVideoError()
    url = m.baseUrl + m.streamPath

    m.status.opacity = 1
    m.status.text = "ERROR:" + chr(10) + m.video.errorMsg + chr(10) + url
end sub

function onKeyEvent(key as string, press as boolean) as boolean
    if press = false then return false

    if key = "right"
        cycleSleepTimerForward()
        return true
    else if key = "left"
        cycleSleepTimerBack()
        return true
    else if key = "OK"
        showBug()
        return true
    else if key = "back"
        m.video.control = "stop"
        return false
    end if

    return true
end function
