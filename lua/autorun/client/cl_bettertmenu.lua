if engine.ActiveGamemode() == "terrortown" then 
  local ply = LocalPlayer()

  -- util_get_equipment_data.lua
  local fallbackModels = {
    ["weapon_ttt_c4"] = "models/weapons/w_c4_planted.mdl",
    ["weapon_ttt_knife"] = "models/weapons/w_knife_t.mdl",
    ["weapon_ttt_binoculars"] = "models/maxofs2d/camera.mdl",
    ["item_armor"] = "models/Items/hevsuit.mdl",
    ["item_disg"] = "models/barneyhelmet_faceplate.mdl",
    ["item_radar"] = "models/props_rooftop/roof_dish001.mdl"
  }

  local function ItemIsWeapon(item) return not tonumber(item.id) end
  local function CanCarryWeapon(item) return LocalPlayer():CanCarryType(item.Kind) end

  -- Utility functions to make this work
  local function getAllItems()
      local items = {}

      local role = ply:GetRole()

      if role ~= 0 then
        for k, v in pairs(EquipmentItems[role]) do
          table.insert(items, v)
        end
      end
      
      for k, v in pairs(weapons.GetList()) do
        if v.CanBuy and table.HasValue(v.CanBuy, role) then
          v.id = WEPS.GetClass(v)
          table.insert(items, v)
        end
      end

      return items
  end

  local function canOrderItem(item)
    local credits = ply:GetCredits()
    local has_credits = credits > 0

    local item_owned = tonumber(item.id) and ply:HasEquipmentItem(tonumber(item.id))
    local weapon_slot_occupied = ItemIsWeapon(item) and not CanCarryWeapon(item)
    local limited_stock = item.limited and ply:HasBought(tostring(item.id))

    local can_order = has_credits and not item_owned and not weapon_slot_occupied and not limited_stock

    return can_order, has_credits, item_owned, weapon_slot_occupied, limited_stock
  end

  local function attemptOrderEquipment(item)
    if canOrderItem(item) then RunConsoleCommand("ttt_order_equipment", item.id) end
  end

  local function deriveDisabledText(item)
    local _, has_credits, item_owned, weapon_slot_occupied, limited_stock = canOrderItem(item)

    local parts = {}

    if not has_credits then
        table.insert(parts, "Not enough credits")
    end

    if weapon_slot_occupied then
        table.insert(parts, "Weapon slot occupied")
    end

    if item_owned or limited_stock then
        table.insert(parts, "Out of stock")
    end

    if #parts == 0 then
        return nil
    end

    local disabledText = table.concat(parts, " & ")
    return "[" .. disabledText .. "]"
  end

  local function getIconColor(item)
    if canOrderItem(item) then return Vector(1, 1, 1) end
    if ply:GetRole() == ROLE_TRAITOR then
      return Vector(0.8, 0.2, 0.2)
    else 
      return Vector(0.6, 0.6, 1)
    end
  end

  local function getAllRadials()
    local radials = {}
    local items = getAllItems()

    for _, item in pairs(items) do
      -- We need a name and a description and a model
      -- Sort out the equipment items first
      if (item.EquipMenuData) then
        PrintTable(item)
        title = LANG.TryTranslation(item.PrintName) or item.PrintName
        desc = LANG.TryTranslation(item.EquipMenuData.desc) or item.EquipMenuData.desc
        model = fallbackModels[item.id] or item.WorldModel
      else
        title = LANG.TryTranslation(item.name) or item.name
        desc = LANG.TryTranslation(item.desc) or item.desc
        model = fallbackModels[item.name] or "models/props_c17/clock01.mdl"
      end

      table.insert(radials, {
        ["label"] = title,
        ["description"] = desc:gsub('[%c]', ' '),
        ["model"] = model,
        onSelect = function() print("select!") attemptOrderEquipment(item) end,
        isDisabled = !canOrderItem(item),
        disabledText = deriveDisabledText(item),
        col = getIconColor(item)
      })
    end

    return radials
  end

  -- wait until RadialMenu addon has loaded
  local function InitTTTMenu()
    if not CreateRadialMenu then
      timer.Simple(0.1, InitTTTMenu)
      return
    end

    hook.Add("TTTBeginRound", "CreateMenu", function()
      radialItems = getAllRadials();
    end)

    local menu = CreateRadialMenu()

    hook.Add("Think", "OpenMyRadialMenu", function()
      if input.IsKeyDown(KEY_R) and not menu.Active and radialItems and #radialItems > 0 then
        menu:Open(radialItems)
      end
    end)
  end

  -- start the wait-for-radial loader
  InitTTTMenu()

  local t_menu = CreateRadialMenu()
  hook.Add("Think", "debugmenu", function ()
    if input.IsKeyDown(KEY_R) and not t_menu.Active and radialItems and #radialItems > 0 then
      local newItems = getAllRadials()
      t_menu:Open(newItems)
    end
  end)
end
