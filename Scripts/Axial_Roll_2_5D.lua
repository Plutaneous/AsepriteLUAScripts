-- Axial_Roll_2_5D by Plutaneous
-- Aseprite Lua script
--
-- Builds a simple faux-3D roll from a single top-down sprite.
-- It estimates row widths and hull thickness from the sprite's alpha silhouette.
-- The original sprite is not modified; a new animated sprite is created.

--------------------------------------------------
-- SETTINGS
--------------------------------------------------

local UNDERSIDE_DARKNESS = 0.35
local SIDE_DARKNESS = 0.20

-- Maximum inferred hull thickness in pixels is derived from sprite width:
-- approximately 8% of width, clamped to 2..12 pixels.

--------------------------------------------------
-- FRAME COUNT DIALOG
--------------------------------------------------

local dialog = Dialog("Spaceship Axial Roll (2.5D)")
local accepted = false

dialog:label{ text = "Create a faux-3D roll from the current sprite frame." }

dialog:label{ text = "Recommended: 16-24 frames. Enter a whole number from 4 to 120." }
dialog:entry{ id = "frames", label = "Frame count:", text = "16" }

dialog:label{ text = "Suggested duration: 50-250 ms. Lower values play faster." }
dialog:entry{ id = "duration", label = "Frame duration (ms):", text = "100" }

dialog:combobox{ id = "direction", label = "Roll direction:", options = { "Right", "Left" }, option = "Right" }

dialog:button
{
  text = "Generate",
  onclick = function()
    accepted = true
    dialog:close()
  end
}

dialog:button
{
  text = "Cancel",
  onclick = function()
    dialog:close()
  end
}

dialog:show()

if not accepted then
  return
end

local frameCount = tonumber(dialog.data.frames)
local frameDuration = tonumber(dialog.data.duration)
local rollDirection = (dialog.data.direction == "Left") and -1 or 1

if not frameCount or frameCount ~= math.floor(frameCount)
  or frameCount < 4 or frameCount > 120 then
  app.alert("Please enter a whole number from 4 to 120 for frame count.")
  return
end

if not frameDuration or frameDuration ~= math.floor(frameDuration)
  or frameDuration < 1 or frameDuration > 1000 then
  app.alert("Please enter a whole number from 1 to 1000 for frame duration.")
  return
end

--------------------------------------------------
-- SOURCE SPRITE
--------------------------------------------------

local source = app.activeSprite
if not source then
  app.alert("Please open a sprite first.")
  return
end

local sourceFrameNumber = app.frame.frameNumber
local width = source.width
local height = source.height
local pc = app.pixelColor
local rgba = pc.rgba
local rgbaA = pc.rgbaA
local rgbaR = pc.rgbaR
local rgbaG = pc.rgbaG
local rgbaB = pc.rgbaB

local original = Image(width, height, ColorMode.RGB)
original:drawSprite(source, sourceFrameNumber, Point(0, 0))

--------------------------------------------------
-- OPTIONAL SOLID-BACKGROUND GUESS
--------------------------------------------------

-- If the four corners are opaque and at least two share an exact color,
-- treat that color as a possible flat background. Remove only matching
-- pixels connected to the canvas border, so same-colored details inside
-- the ship are retained. Transparent-background sprites are left alone.
local cornerPoints = 
{
  { x = 0, y = 0 },
  { x = width - 1, y = 0 },
  { x = 0, y = height - 1 },
  { x = width - 1, y = height - 1 }
}
local cornerColors = {}
local candidateKey = nil
local candidateCount = 0

local function colorKey(pixel)
  return tostring(rgbaR(pixel)) .. ":" .. tostring(rgbaG(pixel)) .. ":" .. tostring(rgbaB(pixel))
end

for _, point in ipairs(cornerPoints) do
  local pixel = original:getPixel(point.x, point.y)
  if rgbaA(pixel) > 0 then
    local key = colorKey(pixel)
    cornerColors[#cornerColors + 1] = { key = key, r = rgbaR(pixel), g = rgbaG(pixel), b = rgbaB(pixel) }
  end
end

for _, color in ipairs(cornerColors) do
  local count = 0
  for _, other in ipairs(cornerColors) do
    if other.key == color.key then count = count + 1 end
  end
  if count > candidateCount then
    candidateCount = count
    candidateKey = color.key
  end
end

if candidateKey ~= nil and candidateCount >= 2 and #cornerColors == 4 then
  local candidateR, candidateG, candidateB
  for _, color in ipairs(cornerColors) do
    if color.key == candidateKey then
      candidateR, candidateG, candidateB = color.r, color.g, color.b
      break
    end
  end

  local visited = {}
  local queueX, queueY = {}, {}
  local head, tail = 1, 0

  local function enqueueIfBackground(x, y)
    if x < 0 or x >= width or y < 0 or y >= height then return end
    local index = y * width + x + 1
    if visited[index] then return end
    visited[index] = true
    local pixel = original:getPixel(x, y)
    if rgbaA(pixel) > 0 and rgbaR(pixel) == candidateR
      and rgbaG(pixel) == candidateG and rgbaB(pixel) == candidateB then
      tail = tail + 1
      queueX[tail] = x
      queueY[tail] = y
    end
  end

  for x = 0, width - 1 do
    enqueueIfBackground(x, 0)
    enqueueIfBackground(x, height - 1)
  end
  for y = 0, height - 1 do
    enqueueIfBackground(0, y)
    enqueueIfBackground(width - 1, y)
  end

  while head <= tail do
    local x = queueX[head]
    local y = queueY[head]
    head = head + 1
    original:drawPixel(x, y, rgba(candidateR, candidateG, candidateB, 0))
    enqueueIfBackground(x - 1, y)
    enqueueIfBackground(x + 1, y)
    enqueueIfBackground(x, y - 1)
    enqueueIfBackground(x, y + 1)
  end
end

--------------------------------------------------
-- ANALYZE ALPHA SILHOUETTE AND COLORS
--------------------------------------------------

local rowBounds = {}
local maxRowWidth = 0
local sumR, sumG, sumB, visibleCount = 0, 0, 0, 0

for y = 0, height - 1 do
  local left = nil
  local right = nil

  for x = 0, width - 1 do
    local pixel = original:getPixel(x, y)
    if rgbaA(pixel) > 0 then
      if left == nil then left = x end
      right = x
      sumR = sumR + rgbaR(pixel)
      sumG = sumG + rgbaG(pixel)
      sumB = sumB + rgbaB(pixel)
      visibleCount = visibleCount + 1
    end
  end

  if left ~= nil then
    local rowWidth = right - left + 1
    rowBounds[y] = { left = left, right = right, width = rowWidth }
    if rowWidth > maxRowWidth then
      maxRowWidth = rowWidth
    end
  end
end

if visibleCount == 0 or maxRowWidth == 0 then
  app.alert("The current frame contains no visible pixels.")
  return
end

local averageR = sumR / visibleCount
local averageG = sumG / visibleCount
local averageB = sumB / visibleCount

local undersideR = math.floor(averageR * UNDERSIDE_DARKNESS + 0.5)
local undersideG = math.floor(averageG * UNDERSIDE_DARKNESS + 0.5)
local undersideB = math.floor(averageB * UNDERSIDE_DARKNESS + 0.5)
local sideR = math.floor(averageR * SIDE_DARKNESS + 0.5)
local sideG = math.floor(averageG * SIDE_DARKNESS + 0.5)
local sideB = math.floor(averageB * SIDE_DARKNESS + 0.5)

-- Estimate thickness from the silhouette. Wider rows (usually wings) are
-- treated as thinner; narrow rows (usually the central fuselage) are thicker.
local maxThickness = math.floor(width * 0.08 + 0.5)
maxThickness = math.max(2, math.min(12, maxThickness))
local rowThickness = {}

for y = 0, height - 1 do
  local bounds = rowBounds[y]
  if bounds then
    local widthRatio = bounds.width / maxRowWidth
    local thicknessRatio = 0.55 + 0.45 * (1 - widthRatio)
    rowThickness[y] = math.max(1, math.floor(maxThickness * thicknessRatio + 0.5))
  end
end

--------------------------------------------------
-- OUTPUT SPRITE
--------------------------------------------------

-- Extra horizontal padding prevents the inferred side hull from clipping.
local marginX = maxThickness + 2
local outputWidth = width + marginX * 2
local output = Sprite(outputWidth, height, ColorMode.RGB)
local outputLayer = output:newLayer()
outputLayer.name = "2.5D Axial Roll"

local centerX = (width - 1) / 2
local outputCenterX = centerX + marginX

local function roundPixel(value)
  return math.floor(value + 0.5)
end

local function drawSideSegment(image, x1, x2, y, alpha)
  local startX = math.min(x1, x2)
  local endX = math.max(x1, x2)
  for x = startX, endX do
    if x >= 0 and x < outputWidth and y >= 0 and y < height then
      image:drawPixel(x, y, rgba(sideR, sideG, sideB, alpha))
    end
  end
end

--------------------------------------------------
-- GENERATE ROLL FRAMES
--------------------------------------------------

for frameIndex = 0, frameCount - 1 do
  local angle = (frameIndex / frameCount) * math.pi * 2 * rollDirection
  local cosine = math.cos(angle)
  local sine = math.sin(angle)
  local showUnderside = cosine < 0

  local image = Image(outputWidth, height, ColorMode.RGB)
  image:clear()

  -- Draw the narrow side surfaces at the left and right silhouette edges.
  -- The projected depth shifts to either side as the ship rolls.
  for y = 0, height - 1 do
    local bounds = rowBounds[y]
    if bounds then
      local thickness = rowThickness[y]
      local depthShift = -thickness * sine
      local leftDx = bounds.left - centerX
      local rightDx = bounds.right - centerX

      local leftTopX = roundPixel(outputCenterX + leftDx * cosine)
      local leftBottomX = roundPixel(outputCenterX + leftDx * cosine + depthShift)
      local rightTopX = roundPixel(outputCenterX + rightDx * cosine)
      local rightBottomX = roundPixel(outputCenterX + rightDx * cosine + depthShift)

      local leftAlpha = rgbaA(original:getPixel(bounds.left, y))
      local rightAlpha = rgbaA(original:getPixel(bounds.right, y))
      drawSideSegment(image, leftTopX, leftBottomX, y, leftAlpha)
      drawSideSegment(image, rightTopX, rightBottomX, y, rightAlpha)
    end
  end

  -- Project the visible top or guessed underside. At edge-on angles, the
  -- top plane collapses to a narrow line while the side hull remains visible.
  for y = 0, height - 1 do
    for x = 0, width - 1 do
      local sourcePixel = original:getPixel(x, y)
      local alpha = rgbaA(sourcePixel)

      if alpha > 0 then
        local dx = x - centerX
        local projectedTopX = roundPixel(outputCenterX + dx * cosine)
        local projectedBottomX = roundPixel(outputCenterX + dx * cosine - rowThickness[y] * sine)

        if showUnderside then
          if projectedBottomX >= 0 and projectedBottomX < outputWidth then
            image:drawPixel(projectedBottomX, y,
              rgba(undersideR, undersideG, undersideB, alpha))
          end
        else
          if projectedTopX >= 0 and projectedTopX < outputWidth then
            image:drawPixel(projectedTopX, y, sourcePixel)
          end
        end
      end
    end
  end

  local outputFrameNumber = frameIndex + 1
  if outputFrameNumber > 1 then
    output:newFrame()
  end

  output:newCel(outputLayer, outputFrameNumber, image, Point(0, 0))
  output.frames[outputFrameNumber].duration = frameDuration / 1000
end

app.alert
{
  title = "2.5D Axial Roll Created!",
  text =
  {
    "Frames: " .. frameCount,
    "Frame duration: " .. frameDuration .. " ms",
    "Estimated max hull thickness: " .. maxThickness .. " px",
    "",
    "The original sprite was not modified.",
    "This is a silhouette-based approximation, not a true 3D reconstruction."
  },
  buttons = {"OK"}
}
