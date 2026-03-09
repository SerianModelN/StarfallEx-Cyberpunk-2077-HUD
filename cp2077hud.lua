--@name CP2077 HUD
--@author C0nnector
--@shared

if SERVER then
    enableHud(owner(), true)
    return
end

hook.add("HUDShouldDraw", "hide_default_hud", function(name)
    if name == "CHudHealth" then return false end
    if name == "CHudBattery" then return false end
    if name == "CHudwarn" then return false end
end)

-- ================================================================
-- COLORS
-- ================================================================
local C = {
    red      = Color(255, 0,   50,  255),
    red_med  = Color(200, 0,   40,  220),
    red_dim  = Color(120, 0,   25,  180),
    red_bg   = Color(18,  0,   8,   210),
    red_glow = Color(255, 0,   50,  60 ),
    white    = Color(255, 255, 255, 255),
    white_d  = Color(200, 200, 200, 180),
    gray     = Color(140, 140, 140, 200),
    black_t  = Color(4,   4,   8,   195),
    black_s  = Color(0,   0,   0,   130),
    cyan     = Color(0,   210, 255, 255),
    cyan_d   = Color(0,   150, 200, 150),
    pink     = Color(255, 60,  120, 255),
    orange   = Color(255, 80,  0,   255),
    map_bg   = Color(8,   6,   12,  230),
    map_grid = Color(255, 0,   50,  18 ),
}

-- ================================================================
-- AMMO MAP
-- ================================================================
local AMMO_MAP = {
    weapon_smg            = "SMG1",
    weapon_mac10          = "SMG1",
    weapon_pistol         = "Pistol",
    weapon_revolver       = "Pistol",
    weapon_shotgun        = "Buckshot",
    weapon_shotgun_double = "Buckshot",
    weapon_ar2            = "AR2",
    weapon_rifle          = "AR2",
    weapon_crossbow       = "XBowBolt",
    weapon_rpg            = "RPG_Round",
    weapon_sniper         = "SniperPenetratedRound",
}

-- ================================================================
-- POLY HELPERS
-- ================================================================
local function polyTL(x, y, w, h, cut)
    return {
        {x = x+cut, y = y    }, {x = x+w, y = y    },
        {x = x+w,   y = y+h  }, {x = x,   y = y+h  },
        {x = x,     y = y+cut},
    }
end

local function polyTR(x, y, w, h, cut)
    return {
        {x = x,       y = y    }, {x = x+w-cut, y = y    },
        {x = x+w,     y = y+cut}, {x = x+w,     y = y+h  },
        {x = x,       y = y+h  },
    }
end

local function polyAllCut(x, y, w, h, cut)
    cut = math.max(cut, 1)
    return {
        {x = x+cut,   y = y      }, {x = x+w-cut, y = y      },
        {x = x+w,     y = y+cut  }, {x = x+w,     y = y+h-cut},
        {x = x+w-cut, y = y+h    }, {x = x+cut,   y = y+h    },
        {x = x,       y = y+h-cut}, {x = x,       y = y+cut  },
    }
end

local function drawPolyOutline(pts, col, lw)
    render.setColor(col)
    for i = 1, #pts do
        local a = pts[i]
        local b = pts[i % #pts + 1]
        if lw and lw > 1 then
            for t = -1, 1 do
                render.drawLine(a.x+t, a.y,   b.x+t, b.y  )
                render.drawLine(a.x,   a.y+t, b.x,   b.y+t)
            end
        else
            render.drawLine(a.x, a.y, b.x, b.y)
        end
    end
end
-- ================================================================
-- HP BAR
-- ================================================================
local function drawHP(x, y, hp, maxhp)
    local w, h  = 380, 34
    local cut   = 20
    local frac  = math.clamp(hp / math.max(maxhp, 1), 0, 1)
    local fillW = math.floor(w * frac)

    render.setColor(C.black_s)
    render.drawPoly(polyTL(x+3, y+3, w, h, cut))
    render.setColor(C.red_bg)
    render.drawPoly(polyTL(x, y, w, h, cut))

    if fillW > 0 then
        if fillW <= cut then
            render.setColor(C.red)
            render.drawRect(x, y+cut-fillW, fillW, h-(cut-fillW))
        else
            render.setColor(C.red)
            render.drawPoly(polyTL(x, y, fillW, h, cut))
        end
        render.setColor(C.pink)
        render.drawRect(x+fillW-2, y, 2, h)
    end

    render.setColor(C.black_s)
    for i = 1, 9 do
        local tx = x+cut+math.floor((w-cut)/10*i)
        render.drawRect(tx, y+1, 1, h-2)
    end

    drawPolyOutline(polyTL(x, y, w, h, cut), C.red_med)

    render.setColor(C.red)
    render.setFont("TargetID")
    render.drawSimpleText(x+cut+5, y-2, "HEALTH", TEXT_ALIGN_LEFT, TEXT_ALIGN_BOTTOM)

    -- HP number (  )
    render.setColor(C.gray)
    render.setFont("TargetID")
    render.drawSimpleText(x+cut+370, y+h/2, tostring(hp), TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)

    render.setColor(C.gray)
    render.setFont("TargetID")
    render.drawSimpleText(x+w+42, y+h/2, "/"..tostring(maxhp), TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)

    if frac < 0.3 then
        local pulse = 120+math.abs(math.sin(timer.curtime()*4))*100
        render.setColor(Color(255,0,50,pulse*0.4))
        render.drawPoly(polyTL(x, y, w, h, cut))
        drawPolyOutline(polyTL(x, y, w, h, cut), Color(255,0,50,pulse))
    end
end

-- ================================================================
-- ARMOR BAR
-- ================================================================
local function drawArmor(x, y, armor, maxArmor)
    local w, h  = 380, 14
    local frac  = math.clamp(armor / math.max(maxArmor, 1), 0, 1)
    local fillW = math.floor(w * frac)

    render.setColor(C.black_s)
    render.drawRect(x, y, w, h)
    render.setColor(C.cyan_d)
    render.drawRect(x, y, fillW, h)
    if fillW > 2 then
        render.setColor(C.cyan)
        render.drawRect(x+fillW-2, y, 2, h)
    end
    render.setColor(Color(0,180,255,160))
    render.drawRectOutline(x, y, w, h)

    render.setColor(C.cyan)
    render.setFont("TargetID")
    render.drawSimpleText(x, y-2, "ARMOR", TEXT_ALIGN_LEFT, TEXT_ALIGN_BOTTOM)
    render.setColor(C.cyan_d)
    render.drawSimpleText(x+w+42, y+h/2, tostring(armor), TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
end

-- ================================================================
-- AMMO PANEL
-- ================================================================
local function drawAmmo(x, y, wepClass, reserve)
    local w, h = 240, 95
    local cut  = 14
    local pts  = polyTL(x, y, w, h, cut)

    render.setColor(C.black_s)
    render.drawPoly(polyTL(x-3, y+3, w, h, cut))
    render.setColor(C.black_t)
    render.drawPoly(pts)

    render.setColor(C.red)
    render.drawRect(x+w-3, y, 3, h)
    render.setColor(C.red_glow)
    render.drawRect(x+cut, y, w-cut, 1)

    local dname = wepClass:upper():gsub("WEAPON_", "")
    render.setColor(C.red)
    render.setFont("TargetID")
    render.drawSimpleText(x+w-230, y+6, dname, TEXT_ALIGN_RIGHT, TEXT_ALIGN_TOP)

    render.setColor(C.pink)
    render.drawRect(x+cut-4, y+24, w-cut-8, 1)

    render.setColor(C.white)
    render.setFont("HudNumbers")
    render.drawSimpleText(x+w-230, y+28, string.format("%04d", math.max(reserve,0)), TEXT_ALIGN_RIGHT, TEXT_ALIGN_TOP)

    --   
    render.setColor(C.pink)
    render.setFont("TargetID")
    render.drawSimpleText(x+9, y+65, "AMMO", TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)

    local dotFrac = math.clamp(reserve/999, 0, 1)
    for i = 1, 10 do
        local dx = x+w-12-(i-1)*18
        render.setColor((i/10) <= dotFrac and C.red or C.red_dim)
        render.drawRect(dx-10, y+84, 12, 4)
    end

    if reserve < 30 then
        local a = 160+math.abs(math.sin(timer.curtime()*6))*95
        render.setColor(C.orange)
        render.setFont("TargetID")
        render.drawSimpleText(x+cut-5, y+78, "LOW !", TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
    end

    drawPolyOutline(pts, C.red_dim)
end
-- ================================================================
-- CROSSHAIR
-- ================================================================
local function drawCrosshair(cx, cy)
    local gap, len = 14, 8
    render.setColor(C.white)
    render.drawRect(cx-gap-len, cy-1, len, 2)
    render.drawRect(cx+gap,     cy-1, len, 2)
    render.drawRect(cx-1, cy-gap-len, 2, len)
    render.drawRect(cx-1, cy+gap,     2, len)

    render.setColor(C.red)
    local bsz, blen = 18, 7
    for _, c in ipairs({
        {cx-bsz, cy-bsz,  1}, {cx+bsz, cy-bsz, -1},
        {cx-bsz, cy+bsz,  1}, {cx+bsz, cy+bsz, -1},
    }) do
        local bx, by, sx = c[1], c[2], c[3]
        render.drawLine(bx, by, bx+blen*sx, by)
        render.drawLine(bx, by, bx, by+blen*(by < cy and 1 or -1))
    end

    render.setColor(C.white)
    render.drawRect(cx-1, cy-1, 2, 2)
end

-- ================================================================
-- MINIMAP
-- ================================================================
local MAP_SCALE    = 8
local MAP_RADIUS   = 1000
local glitchTimer2 = -10
local glitchLine2  = 10
local wallPoints   = 2
local lastWallScan = 0
local WALL_RAYS    = 100

local function scanWalls(ppos, pyaw)
    local t = timer.curtime()
    if t - lastWallScan < 0.1 then return end
    lastWallScan = t

    wallPoints = {}
    local scanDist = MAP_RADIUS * MAP_SCALE * 1000
    local ox = ppos.x
    local oy = ppos.y
    local oz = ppos.z + 80

    for i = 0, WALL_RAYS - 1 do
        local angle    = math.rad(i * (360 / WALL_RAYS))
        local startVec = Vector(ox, oy, oz)
        local endVec   = Vector(
            ox + math.cos(angle) * scanDist,
            oy + math.sin(angle) * scanDist,
            oz
        )
        local tr = trace.trace(startVec, endVec)
        if tr.Hit then
            table.insert(wallPoints, tr.HitPos)
        end
    end
end


local function worldToMap(wx, wy, ox, oy, yaw, cx, cy)
    local dx  =  wx - ox
    local dy  =  wy - oy
    local rad  = math.rad(yaw)
    local sx =  dx * math.sin(rad) - dy * math.cos(rad)
    local sy =  dx * math.cos(rad) + dy * math.sin(rad)
    
    return cx + sx / MAP_SCALE, cy - sy / MAP_SCALE
end

local function drawArrow(cx, cy, size, col)
    local tip = {x = cx,            y = cy - size    }
    local bl  = {x = cx - size*0.6, y = cy + size*0.5}
    local br  = {x = cx + size*0.6, y = cy + size*0.5}
    local bm  = {x = cx,            y = cy + size*0.1}
    render.setColor(col)
    render.drawPoly({tip, br, bm, bl})
    render.setColor(C.white)
    render.drawLine(tip.x, tip.y, br.x, br.y)
    render.drawLine(br.x,  br.y,  bm.x, bm.y)
    render.drawLine(bm.x,  bm.y,  bl.x, bl.y)
    render.drawLine(bl.x,  bl.y,  tip.x, tip.y)
end

local function drawMinimap(SW, SH, ply)
    local MW, MH = 250, 250
    local MX     = SW - MW - 28
    local MY     = SH / 2 - MH / 2
    local CX, CY = MX + MW/2, MY + MH/2
    local cut    = 22
    local maxR   = MW/2 - 8
    local pts    = polyAllCut(MX, MY, MW, MH, cut)

    local ppos = ply:getPos()
    local pyaw = ply:getAngles().y

    scanWalls(ppos, pyaw)

    -- Shadow
    render.setColor(C.black_s)
    render.drawPoly(polyAllCut(MX+4, MY+4, MW, MH, cut))

    -- Background
    render.setColor(C.map_bg)
    render.drawPoly(pts)

    -- Grid
    render.setColor(C.map_grid)
    for gx = MX, MX+MW, 30 do render.drawLine(gx, MY, gx, MY+MH) end
    for gy = MY, MY+MH, 30 do render.drawLine(MX, gy, MX+MW, gy) end

    -- Wall sonar rays
    render.setColor(C.red)
    for _, wp in ipairs(wallPoints) do
        local mx, my = worldToMap(wp.x, wp.y, ppos.x, ppos.y, pyaw, CX, CY)
        local ddx    = mx - CX
        local ddy    = my - CY
        if math.sqrt(ddx*ddx+ddy*ddy) < maxR then
            render.drawLine(CX, CY, mx, my)
        end
    end

    -- Wall dots
    for _, wp in ipairs(wallPoints) do
        local mx, my = worldToMap(wp.x, wp.y, ppos.x, ppos.y, pyaw, CX, CY)
        local ddx    = mx - CX
        local ddy    = my - CY
        if math.sqrt(ddx*ddx+ddy*ddy) < maxR then
            render.setColor(C.red)
            render.drawRect(mx-4, my-4, 8, 8)
            render.setColor(C.pink)
            render.drawRect(mx-2, my-2, 4, 4)
        end
    end

    -- Other players
    local allPly = find.allPlayers()
    for _, p in ipairs(allPly) do
        if p ~= ply and p:isValid() and p:isAlive() then
            local pp  = p:getPos()
            local dx  = pp.x - ppos.x
            local dy  = pp.y - ppos.y
            if math.sqrt(dx*dx+dy*dy) < MAP_RADIUS * MAP_SCALE then
                local mx, my = worldToMap(pp.x, pp.y, ppos.x, ppos.y, pyaw, CX, CY)
                local ddx = mx - CX
                local ddy = my - CY
                local r   = math.sqrt(ddx*ddx+ddy*ddy)
                if r > maxR then
                    mx = CX + ddx/r * maxR
                    my = CY + ddy/r * maxR
                end
                render.setColor(C.red)
                render.drawRect(mx-3, my-3, 6, 6)
                render.setColor(C.pink)
                render.drawRectOutline(mx-3, my-3, 6, 6)
            end
        end
    end

    -- Vignette
    render.setColor(C.black_s)
    for i = 1, 3 do
        render.drawPoly(polyAllCut(MX+i, MY+i, MW-i*2, MH-i*2, math.max(cut-i,1)))
    end

    -- Glitch line
    local t = timer.curtime()
    if t - glitchTimer2 > math.random(2,6) then
        glitchTimer2 = t
        glitchLine2  = MY + math.random(0, MH)
    end
    if t - glitchTimer2 < 0.05 then
        render.setColor(C.red)
        render.drawRect(MX, glitchLine2, MW, 2)
    end


    drawArrow(CX, CY, 9, C.white)
    
    
    local compassDirs = {
        {label="N", worldYaw=90 },
        {label="E", worldYaw=0  },
        {label="S", worldYaw=270},
        {label="W", worldYaw=180},
    }
    local compR = MW/2 - 13
    render.setFont("TargetID")
    for _, d in ipairs(compassDirs) do
        -- angle on screen: 0 = right, -90 = up
        local screenDeg = d.worldYaw - pyaw - 90
        local rad       = math.rad(screenDeg)
        local tx        = CX + math.cos(rad) * compR
        local ty        = CY + math.sin(rad) * compR
        -- only draw if inside map bounds
        local ddx = tx - CX
        local ddy = ty - CY
        if math.sqrt(ddx*ddx+ddy*ddy) <= compR + 2 then
            render.setColor(d.label == "N" and C.pink or C.pink)
            render.drawSimpleText(tx, ty, d.label, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        end
    end

    -- Outer frame
    drawPolyOutline(pts, C.red, 2)
    drawPolyOutline(polyAllCut(MX+4,MY+4,MW-8,MH-8,cut-4), C.red)

    -- Corner dots
    render.setColor(C.red)
    for _, corner in ipairs({
        {MX,MY},{MX+MW,MY},{MX,MY+MH},{MX+MW,MY+MH},
    }) do
        render.drawRect(corner[1]-2, corner[2]-2, 4, 4)
    end

    -- Location label (above map)
    local locName = game.getMap():upper()
    local labelW  = #locName * 8 + 55
    local labelH  = 20
    local labelX  = MX 
    local labelY  = MY - labelH - 4
    render.setColor(C.red)
    render.drawPoly({
        {x=labelX,        y=labelY       },
        {x=labelX+labelW, y=labelY       },
        {x=labelX+labelW, y=labelY+labelH},
        {x=labelX+4,      y=labelY+labelH},
    })
    render.setColor(C.black_s)
    render.drawRect(labelX, labelY+0.50175, 4, labelH-1)
    render.setColor(C.white)
    render.setFont("TargetID")
    render.drawSimpleText(labelX+10, labelY+labelH/10, locName, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)

    -- Clock (below map)
    local minutes = math.floor(timer.curtime()/60) % 60
    local seconds = math.floor(timer.curtime()) % 60
    
    render.setColor(C.red)
    render.drawRect(MX+MW-60, MY+MH+6, 80, 18)
    render.setColor(C.red)
    render.setFont("TargetID")
    render.drawSimpleText(MX+MW-45, MY+MH+5,
        string.format("%02d:%02d", minutes, seconds),
        TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
end

-- ================================================================
-- GLITCH 
-- ================================================================
local glitchTimer  = -10
local glitchActive = false
local glitchY      = 0

local function drawGlitch(SW, SH)
    local t = timer.curtime()
    if t - glitchTimer > math.random(1,1) then
        glitchTimer  = t
        glitchActive = math.random() > 0.5
        glitchY      = math.random(0, SH)
    end
    if glitchActive and (t - glitchTimer < 0.08) then
        render.setColor(C.red)
        render.drawRect(0, glitchY,    SW, 2)
        render.drawRect(0, glitchY+50, SW, 1)
        render.setColor(Color(0,200,255,52))
        render.drawRect(0, glitchY+20, SW, 1)
    end
end

local function drawBottomBar(SW, SH)
    render.setColor(C.red)
    render.drawRect(0, SH-3, SW, 2)
    render.setColor(C.red)
    render.drawRect(0, SH-8, SW, 2)
end

-- ================================================================
-- MAIN HUD HOOK
-- ================================================================
hook.add("drawhud", "cp2077_hud", function()
    local SW, SH = render.getResolution()
    local ply    = owner()
    if not ply:isValid() or not ply:isAlive() then return end

    local hp    = ply:getHealth()
    local maxhp = ply:getMaxHealth()
    local armor = 0
    pcall(function() armor = ply:getArmor() end)

    local wepClass = "no_weapon"
    local reserve  = 0
    local wep      = ply:getActiveWeapon()
    if isValid(wep) then
        wepClass = wep:getClass()
        local ammoType = AMMO_MAP[wepClass] or "SMG1"
        pcall(function() reserve = ply:getAmmoCount(ammoType) end)
    end

    drawGlitch(SW, SH)
    drawBottomBar(SW, SH)
    drawHP(28, 48, hp, maxhp)
    drawArmor(28, 92, armor, 100)

    if isValid(wep) then
        drawAmmo(SW-252, SH-155, wepClass, reserve)
    end

    drawCrosshair(SW/2, SH/2)
    drawMinimap(SW, SH/2, ply)
end)



