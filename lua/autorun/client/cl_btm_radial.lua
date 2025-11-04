if engine.ActiveGamemode() ~= "terrortown" then return end

include("cl_btm_utils.lua")
include("cl_btm_items.lua")
include("cl_btm_radiosounds.lua")

local function getTransferCandidates()
  local candidates = {}
  local r = LocalPlayer():GetRole()
   for _, p in player.Iterator() do
      if IsValid(p) and p:IsRole(r) and p != LocalPlayer() then
        local sid = p:SteamID64()
        table.insert(candidates, {
          label = p:Nick(), 
          avatar = sid,
          isDisabled = not (LocalPlayer():GetCredits() > 0) or not p:IsActiveRole(r),
          col = p:IsActiveRole(r) and Vector(1, 0.2, 0.2),
          onSelect = function ()
            RunConsoleCommand("ttt_transfer_credits", sid, "1")
          end
        })
      end
   end
  return candidates
end

local function InitTTTMenu()
  if not CreateRadialMenu then
    timer.Simple(0.1, InitTTTMenu)
    return
  end

  hook.Add("TTTBeginRound", "Radial_TTTBuild", function()
    radialItems = getAllRadials()
    transfer_candidates = getTransferCandidates()
  end)

  local radio_menu = CreateRadialMenu()
  local t_menu = CreateRadialMenu()
  local transfer_menu = CreateRadialMenu()
  
  hook.Add("TTTBoughtItem", "UpdateRadioItems", function(is_item, equipment)
    if equipment == "weapon_ttt_radio" then
      radioItems = getRadioRadials()
    end
  end)

  transfer_candidates = getTransferCandidates()

  --I should probably not update the radials every tick lol
  hook.Add("Think", "Radial_TTTOpen", function()
    if input.IsKeyDown(KEY_Q) and not t_menu.Active and radialItems and #radialItems > 0 then
      radialItems = getAllRadials()
      PrintTable(radialItems)
      t_menu:Open(radialItems, KEY_Q)
    end

    if input.IsKeyDown(KEY_R) and not radio_menu.Active and radioItems and #radioItems > 0 then
      --This is dumb and I should fix it
      radioItems = getRadioRadials()
      radio_menu:Open(radioItems, KEY_R)
    end

    if input.IsKeyDown(KEY_Z) and not transfer_menu.Active and transfer_candidates and #transfer_candidates > 0 then
      transfer_candidates = getTransferCandidates()
      transfer_menu:Open(transfer_candidates, KEY_Z)
    end
  end)
end

InitTTTMenu()
