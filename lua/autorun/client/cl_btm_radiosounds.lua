radioModels = {
    ["scream"]    = "models/Gibs/HGIBS.mdl",                                      -- no obvious model
    ["burning"]   = "models/props_junk/gascan001a.mdl",      -- fire source-ish
    ["explosion"] = "models/props_explosive/explosive_butane_can02.mdl", -- placeholder debris
    ["footsteps"] = "models/zombie/zombie_soldier_legs.mdl",                                      -- not tied to an item
--models/props_explosive/explosive_butane_can02.mdl
    -- weapons
    ["pistol"]    = "models/weapons/w_pistol.mdl",
    ["shotgun"]   = "models/weapons/w_shotgun.mdl",
    ["mac10"]     = "models/weapons/w_smg_mac10.mdl",
    ["deagle"]    = "models/weapons/w_pist_deagle.mdl",
    ["m16"]       = "models/weapons/w_rif_m4a1.mdl",
    ["rifle"]     = "models/weapons/w_snip_awp.mdl",
    ["huge"]      = "models/weapons/w_mach_m249para.mdl",
    ["glock"]     = "models/weapons/w_pist_glock18.mdl",

    -- equipment / misc
    ["beeps"]     = "models/weapons/w_c4_planted.mdl",               -- C4 beeping
    ["sipistol"]  = "models/weapons/w_pist_usp_silencer.mdl",
    ["teleport"]  = "models/props_lab/tpplug.mdl",           -- teleporter cable plug (best fit)
    ["hstation"]  = "models/props/cs_office/microwave.mdl"   -- microwave health station
}

function getRadioRadials()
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
        model = radioModels[sound] or nil,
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

