local lg, lk, lm = love.graphics, love.keyboard, math

local SCREEN_W, SCREEN_H = 600, 800
local INVADER_LEFT, INVADER_RIGHT = 20, 580
local BULLET_SPEED = 500

local COLOUR = {
    green = {0, 1, 0.6},
    pink  = {1, 0.2, 0.8},
    blue  = {0.3, 0.9, 1}
}

local _state = {
    player = {},
    invaders = {},
    wave = 1,
    invader_speed = 40,
    game_over = false
}

local function make_wave()
    local s = _state
    s.invaders = {}
    for row = 1, s.wave do
        for i = 1, 6 do
            s.invaders[#s.invaders + 1] = {
                x = i * 80, y = 60 * row, w = 30, h = 20, alive = true
            }
        end
    end
end

local function spawn_bullet()
    local p = _state.player
    p.bullets[#p.bullets + 1] = {x = p.x + p.w / 2 - 2, y = p.y}
end

function love.load()
    love.window.setTitle("Neon Invaders")
    love.window.setMode(SCREEN_W, SCREEN_H)
    lg.setBackgroundColor(0, 0, 0)

    _state.player = {
        x = SCREEN_W / 2, y = SCREEN_H - 50, w = 40, h = 10,
        speed = 300, bullets = {}, rate = 0.25, shoot_timer = 0
    }

    _state.wave, _state.invader_speed, _state.game_over = 1, 40, false
    make_wave()
end

function love.keypressed(key)
    local s, p = _state, _state.player
    if s.game_over then
        if key == "return" or key == "space" then
            s.wave, s.invader_speed, s.game_over = 1, 40, false
            p.bullets = {}
            make_wave()
        end
        return
    end

    if key == "space" and p.shoot_timer <= 0 then
        spawn_bullet()
        p.shoot_timer = p.rate
    end
end

function love.update(dt)
    local s, p = _state, _state.player
    if s.game_over then return end

    if lk.isDown("a") then p.x = p.x - p.speed * dt end
    if lk.isDown("d") then p.x = p.x + p.speed * dt end

    p.x = lm.max(0, lm.min(SCREEN_W - p.w, p.x))
    if p.shoot_timer > 0 then p.shoot_timer = p.shoot_timer - dt end

    local invs = s.invaders
    local edge, all_dead = false, true

    for i = #p.bullets, 1, -1 do
        local b = p.bullets[i]
        b.y = b.y - BULLET_SPEED * dt

        if b.y < 0 then
            table.remove(p.bullets, i)
        else
            for j = 1, #invs do
                local inv = invs[j]
                if inv.alive and
                   b.x < inv.x + inv.w and b.x + 4 > inv.x and
                   b.y < inv.y + inv.h and b.y + 10 > inv.y then
                    inv.alive = false
                    table.remove(p.bullets, i)
                    break
                end
            end
        end
    end

    for j = 1, #invs do
        local inv = invs[j]
        if inv.alive then
            inv.x = inv.x + s.invader_speed * dt
            all_dead = false
            if inv.x < INVADER_LEFT or inv.x > INVADER_RIGHT then
                edge = true
            end
        end
    end

    if edge then
        s.invader_speed = -s.invader_speed
        for j = 1, #invs do
            local inv = invs[j]
            inv.y = inv.y + 20
            if inv.y + inv.h >= p.y then s.game_over = true end
        end
    end

    if all_dead then
        s.wave = s.wave + 1
        s.invader_speed = s.invader_speed * 1.1
        make_wave()
    end
end

function love.draw()
    local s, p = _state, _state.player
    local w = lg.getWidth()

    lg.setColor(COLOUR.blue)
    lg.rectangle("fill", p.x, p.y, p.w, p.h)

    lg.setColor(COLOUR.pink)
    for _, b in ipairs(p.bullets) do
        lg.rectangle("fill", b.x, b.y, 4, 10)
    end

    lg.setColor(COLOUR.green)
    for _, inv in ipairs(s.invaders) do
        if inv.alive then
            lg.rectangle("fill", inv.x, inv.y, inv.w, inv.h)
        end
    end

    lg.setColor(COLOUR.pink)
    local font = lg.getFont()
    local wave_text = "Wave " .. s.wave
    local controls_text = "A - Left   D - Right   SPACE - Shoot"
    lg.print(wave_text, (w - font:getWidth(wave_text)) / 2, 10)
    lg.print(controls_text, (w - font:getWidth(controls_text)) / 2, 30)

    if s.game_over then
        lg.printf("GAME OVER\nPress ENTER or SPACE to Restart", 0, 350, w, "center")
    end
end