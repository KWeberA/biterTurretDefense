local function ingredient(name, amount)
  return {type = "item", name = name, amount = amount}
end

local function set_recipe(name, ingredients, energy_required)
  local recipe = data.raw.recipe[name]
  if not recipe then
    return
  end

  recipe.ingredients = ingredients
  if energy_required then
    recipe.energy_required = energy_required
  end
end

local function set_technology(name, values)
  local technology = data.raw.technology[name]
  if not technology then
    return
  end

  for key, value in pairs(values) do
    technology[key] = value
  end

  technology.visible_when_disabled = true
end

local red_green = {
  {"automation-science-pack", 1},
  {"logistic-science-pack", 1}
}

local red_green_military = {
  {"automation-science-pack", 1},
  {"logistic-science-pack", 1},
  {"military-science-pack", 1}
}

local red_green_military_chemical = {
  {"automation-science-pack", 1},
  {"logistic-science-pack", 1},
  {"military-science-pack", 1},
  {"chemical-science-pack", 1}
}

set_recipe("laser-turret", {
  ingredient("steel-plate", 12),
  ingredient("battery", 8),
  ingredient("electronic-circuit", 20),
  ingredient("iron-gear-wheel", 10)
}, 12)

set_recipe("flamethrower-turret", {
  ingredient("steel-plate", 24),
  ingredient("engine-unit", 10),
  ingredient("pipe", 20),
  ingredient("iron-gear-wheel", 12)
}, 15)

set_recipe("artillery-turret", {
  ingredient("steel-plate", 70),
  ingredient("iron-gear-wheel", 50),
  ingredient("advanced-circuit", 30),
  ingredient("concrete", 40)
}, 25)

set_recipe("artillery-shell", {
  ingredient("steel-plate", 8),
  ingredient("explosives", 10),
  ingredient("plastic-bar", 6),
  ingredient("advanced-circuit", 2)
}, 8)

set_technology("laser-turret", {
  prerequisites = {"physical-projectile-damage-1"},
  unit = {
    count = 60,
    ingredients = red_green,
    time = 20
  }
})

set_technology("flamethrower", {
  prerequisites = {"laser-turret", "weapon-shooting-speed-1"},
  unit = {
    count = 100,
    ingredients = red_green_military,
    time = 20
  }
})

set_technology("artillery", {
  prerequisites = {"flamethrower", "laser-shooting-speed-1"},
  unit = {
    count = 180,
    ingredients = red_green_military_chemical,
    time = 30
  }
})

set_technology("physical-projectile-damage-1", {
  prerequisites = {},
  unit = {
    count = 40,
    ingredients = red_green,
    time = 15
  }
})

set_technology("physical-projectile-damage-2", {
  prerequisites = {"physical-projectile-damage-1"},
  unit = {
    count = 80,
    ingredients = red_green_military,
    time = 20
  }
})

set_technology("weapon-shooting-speed-1", {
  prerequisites = {"physical-projectile-damage-1"},
  unit = {
    count = 50,
    ingredients = red_green,
    time = 15
  }
})

set_technology("weapon-shooting-speed-2", {
  prerequisites = {"weapon-shooting-speed-1"},
  unit = {
    count = 90,
    ingredients = red_green_military,
    time = 20
  }
})

set_technology("laser-shooting-speed-1", {
  prerequisites = {"laser-turret"},
  unit = {
    count = 50,
    ingredients = red_green,
    time = 15
  }
})

set_technology("laser-shooting-speed-2", {
  prerequisites = {"laser-shooting-speed-1"},
  unit = {
    count = 100,
    ingredients = red_green_military_chemical,
    time = 20
  }
})

set_technology("energy-weapons-damage-1", {
  prerequisites = {"laser-turret"},
  unit = {
    count = 60,
    ingredients = red_green,
    time = 15
  }
})

set_technology("energy-weapons-damage-2", {
  prerequisites = {"energy-weapons-damage-1"},
  unit = {
    count = 110,
    ingredients = red_green_military_chemical,
    time = 20
  }
})

set_technology("refined-flammables-1", {
  prerequisites = {"flamethrower"},
  unit = {
    count = 60,
    ingredients = red_green_military,
    time = 20
  }
})

set_technology("refined-flammables-2", {
  prerequisites = {"refined-flammables-1"},
  unit = {
    count = 110,
    ingredients = red_green_military_chemical,
    time = 20
  }
})

if mods["space-age"] then
  set_recipe("rocket-turret", {
    ingredient("steel-plate", 30),
    ingredient("advanced-circuit", 25),
    ingredient("low-density-structure", 10),
    ingredient("processing-unit", 8)
  }, 20)

  set_recipe("railgun-turret", {
    ingredient("steel-plate", 40),
    ingredient("battery", 30),
    ingredient("low-density-structure", 12),
    ingredient("processing-unit", 16),
    ingredient("electric-engine-unit", 8)
  }, 24)

  set_recipe("railgun-ammo", {
    ingredient("steel-plate", 2),
    ingredient("battery", 4),
    ingredient("processing-unit", 1)
  }, 6)

  set_technology("rocket-turret", {
    prerequisites = {"artillery"},
    unit = {
      count = 240,
      ingredients = red_green_military_chemical,
      time = 30
    }
  })

  set_technology("railgun", {
    prerequisites = {"rocket-turret"},
    unit = {
      count = 320,
      ingredients = red_green_military_chemical,
      time = 30
    }
  })
end
