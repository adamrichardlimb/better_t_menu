function getAllItems()
  local items = {}
  local role = LocalPlayer():GetRole()

  if role ~= 0 then
    for _, v in pairs(EquipmentItems[role]) do
      table.insert(items, v)
    end
  end

  for _, v in pairs(weapons.GetList()) do
    if v.CanBuy and table.HasValue(v.CanBuy, role) then
      v.id = WEPS.GetClass(v)
      table.insert(items, v)
    end
  end

  PrintTable(items)

  return items
end

function getAllRadials()
  local radials = {}
  local items = getAllItems()

  for _, item in ipairs(items) do
    local title, desc, model

    if item.EquipMenuData then
      title = LANG.TryTranslation(item.PrintName) or item.PrintName
      desc = LANG.TryTranslation(item.EquipMenuData.desc) or item.EquipMenuData.desc
      model = fallbackModels[item.id] or item.WorldModel
    else
      title = LANG.TryTranslation(item.name) or item.name
      desc = LANG.TryTranslation(item.desc) or item.desc
      model = fallbackModels[item.name] or "models/props_c17/clock01.mdl"
    end

    table.insert(radials, {
      label = title,
      description = desc:gsub("[%c]", " "),
      model = model,
      onSelect = function() attemptOrderEquipment(item) end,
      isDisabled = not canOrderItem(item),
      disabledText = deriveDisabledText(item),
      col = getIconColor(item)
    })
  end

  return radials
end
