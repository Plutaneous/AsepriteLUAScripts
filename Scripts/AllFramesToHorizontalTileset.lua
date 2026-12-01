-- FramesToHorizontalTileset by Plutaneous
-- Aseprite Lua Script
--
-- Export All Frames to Horizontal Tileset
--
-- Takes every frame of the active sprite and places
-- them horizontally into a new sprite.
--
-- Original sprite remains unchanged.
-- The resulting tileset is opened as a new, unsaved sprite.

local source = app.activeSprite

if not source then
  app.alert("Please open an Aseprite file first.")
  return
end

local frameCount = #source.frames
local frameWidth = source.width
local frameHeight = source.height

-- Create a new sprite large enough for every frame.
local outputWidth = frameWidth * frameCount
local outputHeight = frameHeight

local output = Sprite
(
  outputWidth,
  outputHeight,
  source.colorMode
)

-- Create a single layer for the tileset.
local layer = output:newLayer()
layer.name = "Tileset"

-- Create the image that will contain all frames.
local sheet = Image
(
  outputWidth,
  outputHeight,
  source.colorMode
)

sheet:clear()

-- Draw every frame side by side.
for frameIndex = 1, frameCount do

  local x = (frameIndex - 1) * frameWidth

  sheet:drawSprite
  (
    source,
    frameIndex,
    Point(x, 0)
  )

end

-- Place the completed image into the new sprite.
output:newCel
(
  layer,
  1,
  sheet,
  Point(0, 0)
)

app.alert
{
  title = "Tileset Created!",
  text =
  {
    "Frames: " .. frameCount,
    "Tile size: " .. frameWidth .. " x " .. frameHeight,
    "Tileset size: " .. outputWidth .. " x " .. outputHeight,
    "",	
    "The tileset is ready to edit or save."
  },
  buttons = {"OK"}
}
