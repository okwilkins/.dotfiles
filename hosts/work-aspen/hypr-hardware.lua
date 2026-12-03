-- https://wiki.hypr.land/Configuring/Basics/Monitors/
-- To find monitors, run: hyprctl monitors
--   highres:      get the best possible resolution
--   auto:         position automatically
--   1.5:          scale to 1.5 times
--   bitdepth,10:  enable 10 bit support

-- Monitor eDP-1 (ID 0):
--         description: Sharp Corporation 0x149A
--         availableModes: 1920x1080@60.00Hz

-- Monitor Virtual-1 (ID 0):
-- 	1280x800@143.99800 at 0x0
-- 	description: Red Hat Inc. QEMU Monitor
-- 	make: Red Hat, Inc.
-- 	model: QEMU Monitor
-- 	physical size (mm): 320x200
-- 	serial:
-- 	active workspace: 1 (1)
-- 	special workspace:  ()
-- 	reserved: 0 109 0 0
-- 	scale: 1
-- 	transform: 0
-- 	focused: yes
-- 	dpmsStatus: 1
-- 	vrr: false
-- 	solitary: 0
-- 	solitaryBlockedBy: windowed mode,missing candidate,config error
-- 	activelyTearing: false
-- 	tearingBlockedBy: next frame is not torn,user settings,missing candidate
-- 	directScanoutTo: 0
-- 	directScanoutBlockedBy: user settings,software renders/cursors,missing candidate
-- 	disabled: false
-- 	currentFormat: XRGB8888
-- 	mirrorOf: none
-- 	availableModes: 1280x800@144.00Hz 5120x2160@50.00Hz 4096x2160@50.00Hz 3840x2160@60.00Hz 3840x2160@59.94Hz 3840x2160@50.00Hz 1920x1440@60.00Hz 2560x1080@50.00Hz 1856x1392@59.99Hz 1792x1344@60.00Hz 2048x1152@60.00Hz 1920x1200@59.88Hz 1920x1080@60.00Hz 1920x1080@50.00Hz 1600x1200@60.00Hz 1680x1050@59.95Hz 1400x1050@59.98Hz 1280x1024@60.02Hz 1440x900@59.89Hz 1280x960@60.00Hz 1360x768@60.02Hz 1280x768@59.87Hz 1024x768@60.00Hz 800x600@60.32Hz 640x480@60.00Hz 640x480@59.94Hz
-- 	colorManagementPreset: srgb
-- 	sdrBrightness: 1
-- 	sdrSaturation: 1
-- 	sdrMinLuminance: 0.2
-- 	sdrMaxLuminance: 80
-- 	hardwareCursorsInUse: true
-- 	hardwareDetails:
-- 		backend: drm
-- 		hdr: no
-- 		chroma: yes
-- 		bt2020: no
-- 		vrrCapable: no

hl.monitor({ output = "Virtual-1", mode = "3024x1964@144", position = "0x0", scale = 2.0 })
hl.config({ input = { natural_scroll = true } })

hl.on("hyprland.start", function()
    hl.exec_cmd("aspen-clipboard")
end)
