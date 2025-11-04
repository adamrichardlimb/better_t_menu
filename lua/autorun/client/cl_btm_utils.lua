-- Shared helpers for our TTT radial purchase menu

fallbackModels = {
  ["weapon_ttt_c4"] = "models/weapons/w_c4_planted.mdl",
  ["weapon_ttt_knife"] = "models/weapons/w_knife_t.mdl",
  ["weapon_ttt_binoculars"] = "models/maxofs2d/camera.mdl",
  ["item_armor"] = "models/Items/hevsuit.mdl",
  ["item_disg"] = "models/barneyhelmet_faceplate.mdl",
  ["item_radar"] = "models/props_rooftop/roof_dish001.mdl"
}

function ItemIsWeapon(item)
  return not tonumber(item.id)
end

function CanCarryWeapon(item)
  return LocalPlayer():CanCarryType(item.Kind)
end

function canOrderItem(item)
  local credits = LocalPlayer():GetCredits()
  local has_credits = credits > 0

  local item_owned = tonumber(item.id) and LocalPlayer():HasEquipmentItem(tonumber(item.id))
  local weapon_slot_occupied = ItemIsWeapon(item) and not CanCarryWeapon(item)
  local limited_stock = item.limited and LocalPlayer():HasBought(tostring(item.id))

  local can_order = has_credits and not item_owned and not weapon_slot_occupied and not limited_stock

  return can_order, has_credits, item_owned, weapon_slot_occupied, limited_stock
end

function attemptOrderEquipment(item)
  if canOrderItem(item) then RunConsoleCommand("ttt_order_equipment", item.id) end
end

function deriveDisabledText(item)
  local _, has_credits, item_owned, weapon_slot_occupied, limited_stock = canOrderItem(item)
  local parts = {}

  if not has_credits then table.insert(parts, "Not enough credits") end
  if weapon_slot_occupied then table.insert(parts, "Weapon slot occupied") end
  if item_owned or limited_stock then table.insert(parts, "Out of stock") end

  if #parts == 0 then return nil end

  return "[" .. table.concat(parts, " & ") .. "]"
end

function getIconColor(item)
  if canOrderItem(item) then return Vector(1, 1, 1) end
  if LocalPlayer():GetRole() == ROLE_TRAITOR then return Vector(0.8, 0.2, 0.2) end
  return Vector(0.6, 0.6, 1)
end
