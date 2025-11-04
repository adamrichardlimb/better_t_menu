if engine.ActiveGamemode() ~= "terrortown" then return end

include("cl_btm_utils.lua")
include("cl_btm_items.lua")

local function getRadioRadials()
  local radio_sounds = {}

  --If the user has not bought the radio then just show a radial telling them to buy one
  local player_placed_radio = IsValid(LocalPlayer().radio)

  --If the radio is bought and not placed then tell them to place it
  local player_has_radio = LocalPlayer():HasWeapon("weapon_ttt_radio")

  print(player_has_radio, player_placed_radio)

  if not player_has_radio and not player_placed_radio then return end

  if player_has_radio and not player_placed_radio then
    table.insert(radio_sounds, {
      label = "Place the radio in order to play sounds!",
      model = "models/props/cs_office/radio.mdl",
      isDisabled = true,
      col = Vector(0.8, 0.2, 0.2)
    })
    return radio_sounds
  end

  --Otherwise create the radial
  -- Okay so TTT wants us to init TRADIO when the T menu is open and the user has a radio
  -- We are writing our own T menu so we need to do some shenanigans here
  if not TRADIO.Sounds then
    local dummy = vgui.Create("DPanel")
    dummy:SetVisible(false)

    local my_radio = TRADIO.CreateMenu(dummy)

    local radio_elements = my_radio:GetChildren()

    if (#radio_elements < 2) then return end

    -- Iterate over every button
    for _, button in pairs(my_radio:GetChildren()[2]:GetChildren()) do
      -- Because we destroy the dummy panel - we need to make a copy of the value in snd
      local rindex = LocalPlayer().radio:EntIndex()
      local sound = button.snd
      table.insert(radio_sounds, {
        label = button:GetText(),
        onSelect = function ()
          RunConsoleCommand("ttt_radio_play", rindex, sound)
        end
      })
    end

    -- kill panel once initialised
    timer.Simple(0, function()
      if IsValid(dummy) then dummy:Remove() end
    end)

    return radio_sounds
  end
end

local function InitTTTMenu()
  if not CreateRadialMenu then
    timer.Simple(0.1, InitTTTMenu)
    return
  end

  hook.Add("TTTBeginRound", "Radial_TTTBuild", function()
    radialItems = getAllRadials()
  end)

  local t_menu = CreateRadialMenu()
  local radio_menu = CreateRadialMenu()
 
  radialItems = getAllRadials()
  
  hook.Add("TTTBoughtItem", "UpdateRadioItems", function(is_item, equipment)
    if equipment == "weapon_ttt_radio" then
      radioItems = getRadioRadials()
    end
  end)

  --I should probably not update the radials every tick lol
  hook.Add("Think", "Radial_TTTOpen", function()
    if input.IsKeyDown(KEY_Q) and not t_menu.Active and radialItems and #radialItems > 0 then
      radialItems = getAllRadials()
      t_menu:Open(radialItems)
    end

    if input.IsKeyDown(KEY_R) and not radio_menu.Active and radioItems and #radioItems > 0 then
      --This is dumb and I should fix it
      radioItems = getRadioRadials()
      radio_menu:Open(radioItems)
    end
  end)
end

InitTTTMenu()
