function love.load()
    x, y = 100, 100
    width, height = 50, 50
    score = 0
    font = love.graphics.newFont(24) 
    love.graphics.setFont(font) 
    gameState = "title"

    speed = 0.8
    maxSpeed = 1.5
    difficultyTimer = 0 
    difficultyInterval = 5  


    obstacles = {
        { y = 600, w = 100, scored = false },
        { y = 900, w = 600, scored = false },
        { y = 1200, w = 400, scored = false }
    }

    gameOver = false

    -- game graphic

    pipeBody = love.graphics.newImage("assets/pipe.png")
    pipeTop = love.graphics.newImage("assets/pipe_top.png")
    bg = love.graphics.newImage('assets/bg.png')

    pipeHeight = pipeBody:getHeight()
    pipeWidth = pipeBody:getWidth()
    pipeTopHeight = pipeTop:getHeight()
    pipeTopWidth = pipeTop:getWidth()


end

function love.update(dt)
     if gameState ~= "play" then return end
    if gameOver then return end

    difficultyTimer = difficultyTimer + dt
    if difficultyTimer >= difficultyInterval then
        difficultyTimer = 0
        if speed < maxSpeed then
            speed = speed + 0.2
        end
    end

    if (love.keyboard.isDown("left") and x > 0) then
        x = x - 2
    elseif (love.keyboard.isDown("right") and x < 750 ) then
        x = x + 2
    end

    for i, obs in ipairs(obstacles) do
        obs.y = obs.y - speed
        if obs.y <= -60 then
            obs.y = 900
            obs.w = math.random(100, 600)
            obs.scored = false
        end

        -- Cek collision dengan sisi kiri
        if checkCollision(x, y, width, height, 0, obs.y, obs.w, 60) or
           -- sisi kanan
           checkCollision(x, y, width, height, 170 + obs.w, obs.y, 630 - obs.w, 60) then
            gameOver = true
        end
        if obs.y + 20 < y and not obs.scored then
            score = score + 1
            obs.scored = true
        end
    end
end

function love.draw()

    if gameState == "title" then
        love.graphics.printf("FLAPPY BLOCK", 0, 200, 800, "center")
        love.graphics.printf("Press <-- or --> to start", 0, 300, 800, "center")
        return
    end
    if gameOver then
        love.graphics.print("Game Over!", 300, 300)
        love.graphics.printf("Press R to restart", 0, 400, 800, "center")
        return
    end
    love.graphics.draw(bg, 0, 0)

    love.graphics.rectangle('fill', x, y, width, height)

    for _, obs in ipairs(obstacles) do
        love.graphics.rectangle('fill', 0, obs.y, obs.w, 60)
        love.graphics.rectangle('fill', 170 + obs.w, obs.y, 630 - obs.w, 60)

        local scaleX = obs.w / pipeWidth

        -- Gambar bagian kiri
        love.graphics.draw(pipeBody, 0, obs.y, 0, scaleX, 1)
        love.graphics.draw(pipeTop, obs.w - pipeTopWidth * scaleX, obs.y, 0, 1, 1)

        -- Gambar bagian kanan
        local rightX = 170 + obs.w
        local rightWidth = 630 - obs.w
        local rightScaleX = rightWidth / pipeWidth

        love.graphics.draw(pipeBody, rightX, obs.y, 0, rightScaleX, 1)
        love.graphics.draw(pipeTop, rightX, obs.y, 0, rightScaleX, 1)
    end

    love.graphics.print("Score: " .. tostring(score), 30, 10)


end

function checkCollision(x1,y1,w1,h1, x2,y2,w2,h2)
    return x1 < x2 + w2 and
           x2 < x1 + w1 and
           y1 < y2 + h2 and
           y2 < y1 + h1
end

function love.keypressed(key)
    if gameState == "title" and (key == "left" or key == "right") then
        gameState = "play"
    elseif gameState == "play" and key == "r" and gameOver then
        love.load()
        gameState = "play"
    end
end