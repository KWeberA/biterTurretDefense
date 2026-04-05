local floor = math.floor
local max = math.max
local min = math.min

local SURFACE_NAME = "biter-td-arena"
local SCHEMA_VERSION = 4
local MAX_WAVE = 20
local INITIAL_DELAY_TICKS = 45 * 60
local INTERMISSION_TICKS = 20 * 60
local UPDATE_INTERVAL = 30
local PLAYER_FORCE_NAME = "player"
local ENEMY_FORCE_NAME = "enemy"

local GUI_ROOT = "btd-hud-root"
local GUI_UNLOCK_TABLE = "btd-unlock-table"
local GUI_STATE_FLOW = "btd-state-flow"
local GUI_UNLOCK_BUTTON_PREFIX = "btd-unlock-"

local function rect(x1, y1, x2, y2)
  return {
    left_top = {x = x1, y = y1},
    right_bottom = {x = x2, y = y2}
  }
end

local WORLD_BOUNDS = rect(-144, -144, 144, 136)

local BASE_ZONE = rect(-44, 90, 44, 130)
local START_POWER_PAD = rect(-56, 98, -40, 108)
local LANE_RECTS = {
  rect(-106, -102, 106, -90),
  rect(98, -102, 110, -34),
  rect(-106, -46, 106, -34),
  rect(-110, -46, -98, 22),
  rect(-106, 10, 106, 22),
  rect(98, 10, 110, 78),
  rect(0, 66, 110, 78),
  rect(-6, 66, 6, 114),
  rect(-18, 104, 18, 126)
}

local ACCESS_CORRIDOR = rect(-134, -130, -122, 130)
local ACCESS_BASE_BRANCH = rect(-122, 104, -44, 116)
local ACCESS_SECTOR_2 = rect(-122, 36, -102, 46)
local ACCESS_SECTOR_3 = rect(-122, -62, -30, -52)
local ACCESS_SECTOR_4 = rect(-122, -118, -102, -108)

local SECTOR_2_PAD = rect(-102, 24, 20, 58)
local SECTOR_3_PAD = rect(-30, -72, 104, -48)
local SECTOR_4_PAD = rect(-102, -130, -24, -104)

local POCKET_1_BRIDGE = rect(44, 104, 50, 114)
local POCKET_1_PAD = rect(50, 90, 110, 130)

local POCKET_2_BRIDGE = rect(64, 82, 76, 90)
local POCKET_2_PAD = rect(36, 46, 94, 82)

local OIL_BRIDGE = rect(20, 36, 32, 46)
local OIL_PAD = rect(32, 24, 94, 58)

local LATE_BRIDGE = rect(60, -76, 72, -72)
local LATE_PAD = rect(36, -104, 94, -76)

local RESOURCE_TRIM_AREAS = {
  rect(94, 46, 110, 82),
  rect(94, -130, 110, -76)
}

local V4_DEEPWATER_PATCHES = {
  rect(94, 46, 98, 82),
  rect(98, 78, 110, 82),
  rect(94, 24, 98, 58),
  rect(94, -104, 98, -76),
  rect(98, -104, 110, -102)
}

local V4_LANE_PATCHES = {
  rect(98, 46, 110, 78),
  rect(98, 24, 110, 58),
  rect(98, -102, 110, -76)
}

local LAND_RECTS = {
  {tile = "refined-concrete", area = BASE_ZONE},
  {tile = "concrete", area = START_POWER_PAD},
  {tile = "concrete", area = ACCESS_CORRIDOR},
  {tile = "concrete", area = ACCESS_BASE_BRANCH},
  {tile = "concrete", area = ACCESS_SECTOR_2},
  {tile = "concrete", area = ACCESS_SECTOR_3},
  {tile = "concrete", area = ACCESS_SECTOR_4},
  {tile = "concrete", area = SECTOR_2_PAD},
  {tile = "concrete", area = SECTOR_3_PAD},
  {tile = "concrete", area = SECTOR_4_PAD},
  {tile = "concrete", area = POCKET_1_BRIDGE},
  {tile = "concrete", area = POCKET_1_PAD},
  {tile = "concrete", area = POCKET_2_BRIDGE},
  {tile = "concrete", area = POCKET_2_PAD},
  {tile = "concrete", area = OIL_BRIDGE},
  {tile = "concrete", area = OIL_PAD},
  {tile = "concrete", area = LATE_BRIDGE},
  {tile = "concrete", area = LATE_PAD}
}

local RESERVED_AREAS = {
  rect(-106, -102, 106, -90),
  rect(98, -102, 110, -34),
  rect(-106, -46, 106, -34),
  rect(-110, -46, -98, 22),
  rect(-106, 10, 106, 22),
  rect(98, 10, 110, 78),
  rect(0, 66, 110, 78),
  rect(-8, 66, 8, 126),
  rect(-20, 108, 20, 128)
}

local PATH_WAYPOINTS = {
  {x = 104, y = -96},
  {x = 104, y = -40},
  {x = -104, y = -40},
  {x = -104, y = 16},
  {x = 104, y = 16},
  {x = 104, y = 72},
  {x = 0, y = 72},
  {x = 0, y = 92},
  {x = 0, y = 110}
}

local START_POSITION = {x = 34, y = 120}
local WRECK_POSITION = {x = 0, y = 118}
local WAVE_SPAWN_POSITION = {x = -104, y = -96}

local PERSONAL_STARTER_ITEMS = {
  ["submachine-gun"] = 1,
  ["firearm-magazine"] = 120,
  ["gun-turret"] = 6,
  ["stone-wall"] = 40,
  ["repair-pack"] = 10,
  ["burner-mining-drill"] = 2,
  ["stone-furnace"] = 2,
  ["small-electric-pole"] = 8
}

local STARTER_ITEMS = {
  ["gun-turret"] = 10,
  ["firearm-magazine"] = 450,
  ["stone-wall"] = 120,
  ["repair-pack"] = 25,
  ["transport-belt"] = 150,
  ["underground-belt"] = 20,
  ["splitter"] = 10,
  ["inserter"] = 24,
  ["burner-inserter"] = 12,
  ["small-electric-pole"] = 40,
  ["pipe"] = 60,
  ["pipe-to-ground"] = 12,
  ["boiler"] = 4,
  ["steam-engine"] = 8,
  ["burner-mining-drill"] = 6,
  ["stone-furnace"] = 8,
  ["electric-mining-drill"] = 6,
  ["assembling-machine-1"] = 3,
  ["lab"] = 1,
  ["automation-science-pack"] = 12,
  ["logistic-science-pack"] = 12,
  ["coal"] = 120,
  ["iron-plate"] = 300,
  ["copper-plate"] = 150,
  ["electronic-circuit"] = 50,
  ["iron-gear-wheel"] = 50
}

local BASE_ENABLED_RECIPES = {
  "iron-plate",
  "copper-plate",
  "steel-plate",
  "iron-stick",
  "iron-gear-wheel",
  "copper-cable",
  "electronic-circuit",
  "advanced-circuit",
  "processing-unit",
  "engine-unit",
  "electric-engine-unit",
  "plastic-bar",
  "sulfur",
  "sulfuric-acid",
  "battery",
  "explosives",
  "low-density-structure",
  "stone-brick",
  "concrete",
  "pipe",
  "pipe-to-ground",
  "storage-tank",
  "pump",
  "offshore-pump",
  "basic-oil-processing",
  "advanced-oil-processing",
  "heavy-oil-cracking",
  "light-oil-cracking",
  "lubricant",
  "solid-fuel-from-light-oil",
  "solid-fuel-from-petroleum-gas",
  "solid-fuel-from-heavy-oil",
  "boiler",
  "steam-engine",
  "small-electric-pole",
  "medium-electric-pole",
  "big-electric-pole",
  "substation",
  "transport-belt",
  "underground-belt",
  "splitter",
  "inserter",
  "burner-inserter",
  "fast-inserter",
  "long-handed-inserter",
  "stone-furnace",
  "steel-furnace",
  "electric-furnace",
  "burner-mining-drill",
  "electric-mining-drill",
  "assembling-machine-1",
  "assembling-machine-2",
  "lab",
  "radar",
  "pumpjack",
  "chemical-plant",
  "oil-refinery",
  "automation-science-pack",
  "logistic-science-pack",
  "military-science-pack",
  "chemical-science-pack",
  "firearm-magazine",
  "piercing-rounds-magazine",
  "grenade",
  "stone-wall",
  "repair-pack",
  "gun-turret",
  "rocket",
  "flamethrower-ammo"
}

local TECH_UNLOCKED_RECIPES = {
  "laser-turret",
  "flamethrower",
  "flamethrower-turret",
  "artillery-turret",
  "artillery-shell"
}

local HAND_CRAFT_DISABLED_RECIPES = {
  "advanced-circuit",
  "processing-unit",
  "plastic-bar",
  "battery",
  "low-density-structure",
  "electric-engine-unit",
  "military-science-pack",
  "chemical-science-pack",
  "laser-turret",
  "flamethrower-turret",
  "artillery-turret",
  "artillery-shell"
}

local ALLOWED_TECHS = {
  "physical-projectile-damage-1",
  "physical-projectile-damage-2",
  "weapon-shooting-speed-1",
  "weapon-shooting-speed-2",
  "laser-turret",
  "laser-shooting-speed-1",
  "laser-shooting-speed-2",
  "energy-weapons-damage-1",
  "energy-weapons-damage-2",
  "flamethrower",
  "refined-flammables-1",
  "refined-flammables-2",
  "artillery"
}

local UNLOCKS = {
  {id = "pocket-1", cost = 80, caption = {"biter-turret-defense.unlock-pocket-1"}},
  {id = "pocket-2", cost = 140, caption = {"biter-turret-defense.unlock-pocket-2"}},
  {id = "gate-1", cost = 200, caption = {"biter-turret-defense.unlock-gate-1"}},
  {id = "pocket-3", cost = 260, caption = {"biter-turret-defense.unlock-pocket-3"}},
  {id = "gate-2", cost = 360, caption = {"biter-turret-defense.unlock-gate-2"}},
  {id = "pocket-4", cost = 480, caption = {"biter-turret-defense.unlock-pocket-4"}},
  {id = "gate-3", cost = 650, caption = {"biter-turret-defense.unlock-gate-3"}}
}

local BOSS_WAVES = {
  [5] = true,
  [10] = true,
  [15] = true,
  [20] = true
}

local BASE_ENABLED_RECIPE_SET = {}
local ALL_ALLOWED_RECIPE_SET = {}
local ALLOWED_TECH_SET = {}

for _, recipe_name in ipairs(BASE_ENABLED_RECIPES) do
  BASE_ENABLED_RECIPE_SET[recipe_name] = true
  ALL_ALLOWED_RECIPE_SET[recipe_name] = true
end

for _, recipe_name in ipairs(TECH_UNLOCKED_RECIPES) do
  ALL_ALLOWED_RECIPE_SET[recipe_name] = true
end

for _, tech_name in ipairs(ALLOWED_TECHS) do
  ALLOWED_TECH_SET[tech_name] = true
end

local function is_space_age_active()
  return script.active_mods["space-age"] ~= nil
end

local function register_space_age_content()
  if not is_space_age_active() then
    return
  end

  local extra_recipes = {
    "rocket-turret",
    "railgun-turret",
    "railgun-ammo"
  }

  local extra_techs = {
    "rocket-turret",
    "railgun"
  }

  for _, recipe_name in ipairs(extra_recipes) do
    ALL_ALLOWED_RECIPE_SET[recipe_name] = true
  end

  BASE_ENABLED_RECIPE_SET["rocket"] = true

  for _, tech_name in ipairs(extra_techs) do
    ALLOWED_TECH_SET[tech_name] = true
  end
end

register_space_age_content()

local function get_state()
  storage.biter_turret_defense = storage.biter_turret_defense or {}
  local state = storage.biter_turret_defense

  state.schema_version = state.schema_version or SCHEMA_VERSION
  state.surface_name = state.surface_name or SURFACE_NAME
  state.coins = state.coins or 0
  state.wave_number = state.wave_number or 0
  state.phase = state.phase or "setup"
  state.next_wave_tick = state.next_wave_tick or nil
  state.wreck_unit_number = state.wreck_unit_number or nil
  state.enemy_units = state.enemy_units or {}
  state.extra_health = state.extra_health or {}
  state.active_groups = state.active_groups or {}
  state.spawn_queue = state.spawn_queue or {}
  state.unlocks = state.unlocks or {}
  state.unlock_entities = state.unlock_entities or {}
  state.active_players = state.active_players or 1
  state.current_wave_reward = state.current_wave_reward or 0
  state.steam_warning_printed = state.steam_warning_printed or false
  state.starter_kits = state.starter_kits or {}
  state.personal_starter_enabled = state.personal_starter_enabled or false

  for _, unlock in ipairs(UNLOCKS) do
    if state.unlocks[unlock.id] == nil then
      state.unlocks[unlock.id] = false
    end
    state.unlock_entities[unlock.id] = state.unlock_entities[unlock.id] or {}
  end

  return state
end

local function get_surface()
  local state = get_state()
  return game.surfaces[state.surface_name]
end

local function get_player_force()
  return game.forces[PLAYER_FORCE_NAME]
end

local function get_enemy_force()
  return game.forces[ENEMY_FORCE_NAME]
end

local function is_position_in_area(position, area)
  return position.x >= area.left_top.x and position.x < area.right_bottom.x
    and position.y >= area.left_top.y and position.y < area.right_bottom.y
end

local function areas_overlap(first, second)
  return first.left_top.x < second.right_bottom.x
    and first.right_bottom.x > second.left_top.x
    and first.left_top.y < second.right_bottom.y
    and first.right_bottom.y > second.left_top.y
end

local function is_reserved_position(position)
  for _, area in ipairs(RESERVED_AREAS) do
    if is_position_in_area(position, area) then
      return true
    end
  end
  return false
end

local function is_reserved_area(area)
  for _, reserved_area in ipairs(RESERVED_AREAS) do
    if areas_overlap(area, reserved_area) then
      return true
    end
  end

  return false
end

local function is_reserved_entity(entity)
  if not (entity and entity.valid) then
    return false
  end

  if entity.bounding_box then
    return is_reserved_area(entity.bounding_box)
  end

  return is_reserved_position(entity.position)
end

local function add_rectangle_tiles(target, area, tile_name)
  for x = area.left_top.x, area.right_bottom.x - 1 do
    for y = area.left_top.y, area.right_bottom.y - 1 do
      target[#target + 1] = {
        name = tile_name,
        position = {x = x, y = y}
      }
    end
  end
end

local function clear_arena_entities(surface)
  local entities = surface.find_entities_filtered {area = {
    WORLD_BOUNDS.left_top,
    WORLD_BOUNDS.right_bottom
  }}

  for _, entity in ipairs(entities) do
    if entity.valid and entity.type ~= "character" then
      entity.destroy()
    end
  end
end

local function pave_surface(surface)
  local tiles = {}
  add_rectangle_tiles(tiles, WORLD_BOUNDS, "deepwater")

  for _, entry in ipairs(LANE_RECTS) do
    add_rectangle_tiles(tiles, entry, "stone-path")
  end

  for _, entry in ipairs(LAND_RECTS) do
    add_rectangle_tiles(tiles, entry.area, entry.tile)
  end

  surface.set_tiles(tiles, false, false, false)
  surface.destroy_decoratives {area = {WORLD_BOUNDS.left_top, WORLD_BOUNDS.right_bottom}}
end

local function create_resource_patch(surface, area, resource_name, amount)
  for x = area.left_top.x, area.right_bottom.x - 1 do
    for y = area.left_top.y, area.right_bottom.y - 1 do
      surface.create_entity {
        name = resource_name,
        amount = amount,
        position = {x = x, y = y}
      }
    end
  end
end

local function set_area_tiles(surface, areas, tile_name)
  local tiles = {}

  for _, area in ipairs(areas) do
    add_rectangle_tiles(tiles, area, tile_name)
  end

  surface.set_tiles(tiles, false, false, false)
end

local function clear_resources_in_area(surface, area)
  local resources = surface.find_entities_filtered {
    area = {area.left_top, area.right_bottom},
    type = "resource"
  }

  for _, resource in ipairs(resources) do
    if resource.valid then
      resource.destroy()
    end
  end
end

local function create_oil_patch(surface)
  local positions = {
    {x = 54, y = 40},
    {x = 72, y = 40},
    {x = 90, y = 40}
  }

  for _, position in ipairs(positions) do
    surface.create_entity {
      name = "crude-oil",
      amount = 180000,
      position = position
    }
  end
end

local function build_resources(surface)
  create_resource_patch(surface, rect(-28, 94, -14, 108), "iron-ore", 2200)
  create_resource_patch(surface, rect(14, 94, 28, 108), "copper-ore", 2200)
  create_resource_patch(surface, rect(-36, 116, -22, 126), "coal", 1800)
  create_resource_patch(surface, rect(58, 96, 84, 118), "iron-ore", 5000)
  create_resource_patch(surface, rect(84, 96, 106, 118), "copper-ore", 5000)
  create_resource_patch(surface, rect(46, 52, 76, 76), "coal", 5000)
  create_resource_patch(surface, rect(78, 52, 94, 76), "stone", 4500)
  create_oil_patch(surface)
  create_resource_patch(surface, rect(46, -100, 72, -84), "iron-ore", 7000)
  create_resource_patch(surface, rect(74, -100, 94, -84), "copper-ore", 7000)
  create_resource_patch(surface, rect(46, -120, 72, -106), "coal", 6500)
  create_resource_patch(surface, rect(74, -120, 94, -106), "stone", 6500)
end

local function make_entity_locked(entity)
  if not (entity and entity.valid) then
    return
  end

  entity.minable = false
  entity.destructible = false
  entity.operable = false
end

local function create_blockade_entities(surface, id)
  local force = get_player_force()
  local entities = {}

  local function add_wall(position)
    local wall = surface.create_entity {
      name = "stone-wall",
      position = position,
      force = force
    }
    make_entity_locked(wall)
    entities[#entities + 1] = wall
  end

  local function add_rock(position)
    local rock = surface.create_entity {
      name = "big-rock",
      position = position
    }
    make_entity_locked(rock)
    entities[#entities + 1] = rock
  end

  if id == "pocket-1" then
    add_wall({x = 47, y = 106})
    add_rock({x = 47, y = 108})
    add_wall({x = 47, y = 110})
    add_rock({x = 47, y = 112})
  elseif id == "pocket-2" then
    add_wall({x = 66, y = 86})
    add_rock({x = 70, y = 86})
    add_wall({x = 74, y = 86})
  elseif id == "gate-1" then
    for x = -133, -123, 2 do
      add_wall({x = x, y = 72})
    end
  elseif id == "pocket-3" then
    add_wall({x = 24, y = 38})
    add_rock({x = 24, y = 40})
    add_wall({x = 24, y = 42})
  elseif id == "gate-2" then
    for x = -133, -123, 2 do
      add_wall({x = x, y = 16})
    end
  elseif id == "pocket-4" then
    add_wall({x = 62, y = -74})
    add_rock({x = 66, y = -74})
    add_wall({x = 70, y = -74})
  elseif id == "gate-3" then
    for x = -133, -123, 2 do
      add_wall({x = x, y = -42})
    end
  end

  return entities
end

local function build_blockades(surface)
  local state = get_state()
  for _, unlock in ipairs(UNLOCKS) do
    if not state.unlocks[unlock.id] then
      state.unlock_entities[unlock.id] = create_blockade_entities(surface, unlock.id)
    end
  end
end

local function has_valid_entities(entities)
  if not entities then
    return false
  end

  for _, entity in ipairs(entities) do
    if entity and entity.valid then
      return true
    end
  end

  return false
end

local function sync_schema(surface)
  local state = get_state()
  local previous_schema = state.schema_version

  if previous_schema >= SCHEMA_VERSION then
    return
  end

  if surface and previous_schema < 3 then
    pave_surface(surface)
  end

  if surface and previous_schema < 4 then
    set_area_tiles(surface, V4_DEEPWATER_PATCHES, "deepwater")
    set_area_tiles(surface, V4_LANE_PATCHES, "stone-path")
    for _, area in ipairs(RESOURCE_TRIM_AREAS) do
      clear_resources_in_area(surface, area)
    end
  end

  for _, unlock in ipairs(UNLOCKS) do
    state.unlocks[unlock.id] = state.unlocks[unlock.id] or false

    local unlock_entities = state.unlock_entities[unlock.id] or {}
    if state.unlocks[unlock.id] then
      for _, entity in ipairs(unlock_entities) do
        if entity and entity.valid then
          entity.destroy()
        end
      end
      state.unlock_entities[unlock.id] = {}
    elseif surface and not has_valid_entities(unlock_entities) then
      state.unlock_entities[unlock.id] = create_blockade_entities(surface, unlock.id)
    else
      state.unlock_entities[unlock.id] = unlock_entities
    end
  end

  state.schema_version = SCHEMA_VERSION
end

local function insert_items(entity, items)
  if not (entity and entity.valid and items) then
    return
  end

  for name, count in pairs(items) do
    entity.insert {name = name, count = count}
  end
end

local function give_player_items(player, items)
  if not (player and player.valid and items) then
    return
  end

  local inventory = player.get_main_inventory()
  if not inventory then
    return
  end

  for name, count in pairs(items) do
    local inserted = inventory.insert {
      name = name,
      count = count
    }
    local remainder = count - inserted
    if remainder > 0 then
      player.surface.spill_item_stack {
        position = player.position,
        stack = {name = name, count = remainder},
        enable_looted = false
      }
    end
  end
end

local function grant_personal_starter_kit(player)
  local state = get_state()
  if not state.personal_starter_enabled or state.starter_kits[player.index] then
    return
  end

  give_player_items(player, PERSONAL_STARTER_ITEMS)
  state.starter_kits[player.index] = true
end

local function try_build_steam_power(surface, anchor)
  local layouts = {
    {
      pump = {x = anchor.x - 0.5, y = anchor.y + 0.5},
      pump_direction = defines.direction.east,
      pipe = {x = anchor.x + 0.5, y = anchor.y + 0.5},
      boiler = {x = anchor.x + 3, y = anchor.y + 1},
      boiler_direction = defines.direction.east,
      engines = {
        {x = anchor.x + 7.5, y = anchor.y + 0.5},
        {x = anchor.x + 12.5, y = anchor.y + 0.5}
      }
    },
    {
      pump = {x = anchor.x - 0.5, y = anchor.y + 2.5},
      pump_direction = defines.direction.east,
      pipe = {x = anchor.x + 0.5, y = anchor.y + 2.5},
      boiler = {x = anchor.x + 3, y = anchor.y + 3},
      boiler_direction = defines.direction.east,
      engines = {
        {x = anchor.x + 7.5, y = anchor.y + 2.5},
        {x = anchor.x + 12.5, y = anchor.y + 2.5}
      }
    }
  }

  for _, layout in ipairs(layouts) do
    if surface.can_place_entity {
      name = "offshore-pump",
      position = layout.pump,
      direction = layout.pump_direction,
      force = PLAYER_FORCE_NAME
    } then
      local pump = surface.create_entity {
        name = "offshore-pump",
        position = layout.pump,
        direction = layout.pump_direction,
        force = PLAYER_FORCE_NAME
      }

      local pipe = surface.create_entity {
        name = "pipe",
        position = layout.pipe,
        force = PLAYER_FORCE_NAME
      }

      local boiler = surface.create_entity {
        name = "boiler",
        position = layout.boiler,
        direction = layout.boiler_direction,
        force = PLAYER_FORCE_NAME
      }

      if pump and pipe and boiler then
        insert_items(boiler, {coal = 50})
        local engines = {}
        for _, engine_position in ipairs(layout.engines) do
          local engine = surface.create_entity {
            name = "steam-engine",
            position = engine_position,
            direction = defines.direction.east,
            force = PLAYER_FORCE_NAME
          }
          if not (engine and engine.valid) then
            for _, created_engine in ipairs(engines) do
              if created_engine.valid then
                created_engine.destroy()
              end
            end
            pump.destroy()
            pipe.destroy()
            boiler.destroy()
            engines = nil
            break
          end
          engines[#engines + 1] = engine
        end

        if engines then
          return true
        end
      end

      if pump and pump.valid then
        pump.destroy()
      end
      if pipe and pipe.valid then
        pipe.destroy()
      end
      if boiler and boiler.valid then
        boiler.destroy()
      end
    end
  end

  return false
end

local function build_fallback_power(surface)
  local player_force = get_player_force()
  local solar_positions = {
    {x = -12, y = 102},
    {x = -6, y = 102},
    {x = 0, y = 102},
    {x = 6, y = 102}
  }

  for _, position in ipairs(solar_positions) do
    surface.create_entity {
      name = "solar-panel",
      position = position,
      force = player_force
    }
  end

  surface.create_entity {
    name = "accumulator",
    position = {x = 12, y = 102},
    force = player_force
  }
end

local function set_machine_recipe(entity, recipe_name)
  if entity and entity.valid and entity.get_recipe and entity.set_recipe then
    entity.set_recipe(recipe_name)
  end
end

local function build_starter_base(surface)
  local player_force = get_player_force()
  local state = get_state()

  local wreck = surface.create_entity {
    name = "crash-site-spaceship",
    position = WRECK_POSITION,
    force = player_force
  }
  wreck.minable = false
  state.wreck_unit_number = wreck.unit_number

  local starter_chest = surface.create_entity {
    name = "steel-chest",
    position = {x = 30, y = 108},
    force = player_force
  }
  insert_items(starter_chest, STARTER_ITEMS)

  local ammo_chest = surface.create_entity {
    name = "iron-chest",
    position = {x = -2, y = 104},
    force = player_force
  }
  insert_items(ammo_chest, {["firearm-magazine"] = 200, ["iron-plate"] = 200})

  local ammo_assembler = surface.create_entity {
    name = "assembling-machine-1",
    position = {x = -2, y = 110},
    force = player_force
  }
  set_machine_recipe(ammo_assembler, "firearm-magazine")

  surface.create_entity {
    name = "iron-chest",
    position = {x = -2, y = 116},
    force = player_force
  }

  surface.create_entity {
    name = "inserter",
    position = {x = -2, y = 107},
    direction = defines.direction.south,
    force = player_force
  }

  surface.create_entity {
    name = "inserter",
    position = {x = -2, y = 113},
    direction = defines.direction.south,
    force = player_force
  }

  local lab = surface.create_entity {
    name = "lab",
    position = {x = 14, y = 110},
    force = player_force
  }
  insert_items(lab, {
    ["automation-science-pack"] = 10,
    ["logistic-science-pack"] = 10
  })

  local pole_positions = {
    {x = -18, y = 108},
    {x = -8, y = 108},
    {x = 2, y = 108},
    {x = 12, y = 108},
    {x = 22, y = 108}
  }

  for _, position in ipairs(pole_positions) do
    surface.create_entity {
      name = "small-electric-pole",
      position = position,
      force = player_force
    }
  end

  local burner_drills = {
    {position = {x = -24, y = 100}, direction = defines.direction.east},
    {position = {x = -20, y = 104}, direction = defines.direction.east},
    {position = {x = 18, y = 100}, direction = defines.direction.west},
    {position = {x = 22, y = 104}, direction = defines.direction.west},
    {position = {x = -32, y = 120}, direction = defines.direction.east}
  }

  for _, spec in ipairs(burner_drills) do
    local drill = surface.create_entity {
      name = "burner-mining-drill",
      position = spec.position,
      direction = spec.direction,
      force = player_force
    }
    insert_items(drill, {coal = 50})
  end

  local furnaces = {
    {x = -14, y = 100},
    {x = -10, y = 104},
    {x = 10, y = 100},
    {x = 14, y = 104}
  }

  for _, position in ipairs(furnaces) do
    local furnace = surface.create_entity {
      name = "stone-furnace",
      position = position,
      force = player_force
    }
    insert_items(furnace, {coal = 25})
  end

  local wall_positions = {
    {x = -18, y = 104},
    {x = -14, y = 104},
    {x = -6, y = 104},
    {x = 6, y = 104},
    {x = 10, y = 104},
    {x = 18, y = 104}
  }

  for _, position in ipairs(wall_positions) do
    surface.create_entity {
      name = "stone-wall",
      position = position,
      force = player_force
    }
  end

  local turret_specs = {
    {position = {x = -24, y = 110}, ammo = 80},
    {position = {x = -14, y = 112}, ammo = 120},
    {position = {x = 14, y = 112}, ammo = 120},
    {position = {x = 24, y = 110}, ammo = 80}
  }

  for _, spec in ipairs(turret_specs) do
    local turret = surface.create_entity {
      name = "gun-turret",
      position = spec.position,
      force = player_force
    }
    insert_items(turret, {["firearm-magazine"] = spec.ammo})
  end

  local steam_ready = try_build_steam_power(surface, {x = -56, y = 102})
  build_fallback_power(surface)

  if not steam_ready then
    if not state.steam_warning_printed then
      for _, player in ipairs(game.connected_players) do
        player.print({"biter-turret-defense.warning-steam"})
      end
      state.steam_warning_printed = true
    end
  end

  return wreck
end

local function chart_arena(surface)
  local player_force = get_player_force()
  player_force.set_spawn_position(START_POSITION, surface)
  player_force.chart(surface, {
    {WORLD_BOUNDS.left_top.x, WORLD_BOUNDS.left_top.y},
    {WORLD_BOUNDS.right_bottom.x, WORLD_BOUNDS.right_bottom.y}
  })
end

local function maintain_arena_visibility(surface)
  if not (surface and surface.valid) then
    return
  end

  chart_arena(surface)
end

local function create_arena(rebuild)
  local surface = game.surfaces[SURFACE_NAME]
  if not surface then
    surface = game.create_surface(SURFACE_NAME, {
      no_enemies_mode = true,
      peaceful_mode = true
    })
  end

  if not rebuild then
    return surface
  end

  surface.request_to_generate_chunks({x = 0, y = 0}, 12)
  surface.force_generate_chunk_requests()
  surface.freeze_daytime = true
  surface.daytime = 0.55

  clear_arena_entities(surface)
  pave_surface(surface)
  build_resources(surface)
  build_starter_base(surface)
  build_blockades(surface)
  chart_arena(surface)

  return surface
end

local function get_wreck()
  local state = get_state()
  if not state.wreck_unit_number then
    return nil
  end

  return game.get_entity_by_unit_number(state.wreck_unit_number)
end

local function count_active_players()
  local count = 0
  for _, player in ipairs(game.connected_players) do
    if player.valid
      and player.force.name == PLAYER_FORCE_NAME
      and player.controller_type ~= defines.controllers.spectator then
      count = count + 1
    end
  end

  return max(count, 1)
end

local function player_scale_multiplier(player_count)
  return min(2.2, 1 + 0.4 * max(player_count - 1, 0))
end

local function format_multiplier(multiplier)
  return string.format("%.1f", multiplier)
end

local function reward_for_wave(wave_number, player_count)
  return floor((60 + wave_number * 15) * player_scale_multiplier(player_count))
end

local function distance_squared(a, b)
  local dx = a.x - b.x
  local dy = a.y - b.y
  return dx * dx + dy * dy
end

local function clone_position(position)
  return {x = position.x, y = position.y}
end

local function count_enemy_units()
  local state = get_state()
  local alive = 0
  for unit_number, _ in pairs(state.enemy_units) do
    local unit = game.get_entity_by_unit_number(unit_number)
    if unit and unit.valid then
      alive = alive + 1
    else
      state.enemy_units[unit_number] = nil
      state.extra_health[unit_number] = nil
    end
  end
  return alive
end

local function count_queued_units()
  local state = get_state()
  local total = 0
  for _, batch in ipairs(state.spawn_queue) do
    total = total + batch.total_count
  end
  return total
end

local function count_active_groups_with_members()
  local state = get_state()
  local active_groups = 0

  for unique_id, group_state in pairs(state.active_groups) do
    local group = group_state.group
    if not (group and group.valid) or #group.members == 0 then
      state.active_groups[unique_id] = nil
    else
      active_groups = active_groups + 1
    end
  end

  return active_groups
end

local function total_enemies_remaining()
  return count_enemy_units() + count_queued_units()
end

local function next_unlock()
  local state = get_state()
  for _, unlock in ipairs(UNLOCKS) do
    if not state.unlocks[unlock.id] then
      return unlock
    end
  end
  return nil
end

local function unlock_blockade(unlock_id)
  local state = get_state()
  local entities = state.unlock_entities[unlock_id] or {}
  for _, entity in ipairs(entities) do
    if entity.valid then
      entity.destroy()
    end
  end
  state.unlock_entities[unlock_id] = {}
  state.unlocks[unlock_id] = true
end

local function print_to_force(message)
  local force = get_player_force()
  for _, player in ipairs(force.players) do
    if player.connected then
      player.print(message)
    end
  end
end

local function configure_force(force)
  force.reset_recipes()
  force.reset_technologies()

  for tech_name, technology in pairs(force.technologies) do
    if ALLOWED_TECH_SET[tech_name] then
      technology.enabled = true
    else
      technology.enabled = false
      technology.researched = false
    end
  end

  force.reset_technology_effects()

  for recipe_name, recipe in pairs(force.recipes) do
    if BASE_ENABLED_RECIPE_SET[recipe_name] then
      recipe.enabled = true
    elseif not ALL_ALLOWED_RECIPE_SET[recipe_name] then
      recipe.enabled = false
    end
  end

  for _, recipe_name in ipairs(HAND_CRAFT_DISABLED_RECIPES) do
    if force.recipes[recipe_name] then
      force.set_hand_crafting_disabled_for_recipe(recipe_name, true)
    end
  end

  if is_space_age_active() and force.recipes["rocket"] then
    force.recipes["rocket"].enabled = true
  end

  force.enable_research()
  force.character_build_distance_bonus = 8
  force.character_reach_distance_bonus = 8
  force.share_chart = true
  force.set_cease_fire(ENEMY_FORCE_NAME, false)
  force.set_friend(ENEMY_FORCE_NAME, false)
end

local function configure_enemy_force()
  local enemy = get_enemy_force()
  enemy.ai_controllable = true
  enemy.reset_evolution()
  enemy.set_cease_fire(PLAYER_FORCE_NAME, false)
  enemy.set_friend(PLAYER_FORCE_NAME, false)
end

local function rebuild_unlock_rows(frame)
  local unlock_table = frame[GUI_UNLOCK_TABLE]
  unlock_table.clear()

  local state = get_state()
  local available = next_unlock()

  for _, unlock in ipairs(UNLOCKS) do
    unlock_table.add {
      type = "label",
      caption = unlock.caption
    }

    if state.unlocks[unlock.id] then
      unlock_table.add {
        type = "label",
        caption = {"biter-turret-defense.unlock-bought"}
      }
    elseif available and available.id == unlock.id then
      local button = unlock_table.add {
        type = "button",
        name = GUI_UNLOCK_BUTTON_PREFIX .. unlock.id,
        caption = {"biter-turret-defense.unlock-cost", unlock.caption, unlock.cost}
      }
      button.enabled = state.coins >= unlock.cost
    else
      unlock_table.add {
        type = "label",
        caption = {"biter-turret-defense.unlock-locked", unlock.cost}
      }
    end
  end
end

local function build_player_gui(player)
  if player.gui.left[GUI_ROOT] then
    player.gui.left[GUI_ROOT].destroy()
  end

  local frame = player.gui.left.add {
    type = "frame",
    name = GUI_ROOT,
    direction = "vertical",
    caption = {"biter-turret-defense.hud-title"}
  }

  local state_flow = frame.add {
    type = "flow",
    name = GUI_STATE_FLOW,
    direction = "vertical"
  }
  state_flow.add {type = "label", name = "wave_label"}
  state_flow.add {type = "label", name = "enemy_label"}
  state_flow.add {type = "label", name = "coin_label"}
  state_flow.add {type = "label", name = "reward_label"}
  state_flow.add {type = "label", name = "timer_label"}
  state_flow.add {type = "label", name = "player_scale_label"}

  frame.add {
    type = "label",
    caption = {"biter-turret-defense.unlocks"}
  }

  frame.add {
    type = "label",
    caption = {"biter-turret-defense.unlock-order"}
  }

  frame.add {
    type = "table",
    name = GUI_UNLOCK_TABLE,
    column_count = 2
  }

  rebuild_unlock_rows(frame)
end

local function update_player_gui(player)
  if not player.valid then
    return
  end

  local frame = player.gui.left[GUI_ROOT]
  if not frame then
    build_player_gui(player)
    frame = player.gui.left[GUI_ROOT]
  end

  local state = get_state()
  local wave_label = frame[GUI_STATE_FLOW]["wave_label"]
  local enemy_label = frame[GUI_STATE_FLOW]["enemy_label"]
  local coin_label = frame[GUI_STATE_FLOW]["coin_label"]
  local reward_label = frame[GUI_STATE_FLOW]["reward_label"]
  local timer_label = frame[GUI_STATE_FLOW]["timer_label"]
  local scale_label = frame[GUI_STATE_FLOW]["player_scale_label"]

  local next_wave_number = min(MAX_WAVE, state.wave_number + (state.phase == "intermission" and 1 or 0))
  local next_reward = reward_for_wave(min(MAX_WAVE, max(next_wave_number, 1)), state.active_players)
  local displayed_wave = state.phase == "intermission" and next_wave_number or max(state.wave_number, 1)
  local scale_multiplier = format_multiplier(player_scale_multiplier(state.active_players))

  wave_label.caption = {"biter-turret-defense.wave", displayed_wave}
  enemy_label.caption = {"biter-turret-defense.enemies", total_enemies_remaining()}
  coin_label.caption = {"biter-turret-defense.coins", state.coins}
  scale_label.caption = {"biter-turret-defense.active-players", state.active_players, scale_multiplier}

  if state.phase == "victory" or state.phase == "defeat" then
    reward_label.caption = {"biter-turret-defense.next-reward-none"}
  else
    reward_label.caption = {"biter-turret-defense.next-reward", next_reward}
  end

  if state.phase == "intermission" and state.next_wave_tick then
    timer_label.caption = {"biter-turret-defense.intermission", max(0, floor((state.next_wave_tick - game.tick) / 60))}
  elseif state.phase == "victory" then
    timer_label.caption = {"biter-turret-defense.status-victory"}
  elseif state.phase == "defeat" then
    timer_label.caption = {"biter-turret-defense.status-defeat"}
  else
    timer_label.caption = {"biter-turret-defense.combat"}
  end

  rebuild_unlock_rows(frame)
end

local function refresh_all_guis()
  for _, player in pairs(game.players) do
    update_player_gui(player)
  end
end

local function prepare_player(player)
  local surface = get_surface()
  if not surface then
    return
  end

  player.force = get_player_force()

  if not player.character then
    player.create_character()
    player.teleport(surface.find_non_colliding_position("character", START_POSITION, 16, 0.25) or START_POSITION, surface)
  elseif player.surface ~= surface then
    player.teleport(surface.find_non_colliding_position("character", START_POSITION, 16, 0.25) or START_POSITION, surface)
  end
  grant_personal_starter_kit(player)
  update_player_gui(player)
end

local function spawn_units_for_group(surface, group, batch)
  local state = get_state()
  local total_spawned = 0

  for _, unit_def in ipairs(batch.units) do
    for _ = 1, unit_def.count do
      local position = surface.find_non_colliding_position(unit_def.name, WAVE_SPAWN_POSITION, 10, 0.5) or WAVE_SPAWN_POSITION
      local unit = surface.create_entity {
        name = unit_def.name,
        position = position,
        force = ENEMY_FORCE_NAME
      }

      if unit and unit.valid then
        unit.ai_settings.allow_destroy_when_commands_fail = false
        unit.ai_settings.allow_try_return_to_spawner = false
        group.add_member(unit)
        state.enemy_units[unit.unit_number] = true
        state.extra_health[unit.unit_number] = unit.max_health * unit_def.extra_health_bonus
        total_spawned = total_spawned + 1
      end
    end
  end

  return total_spawned
end

local function issue_group_command(group_state)
  local wreck = get_wreck()
  if not (group_state and group_state.group and group_state.group.valid) then
    return
  end

  if group_state.waypoint_index <= #PATH_WAYPOINTS then
    group_state.group.set_command {
      type = defines.command.go_to_location,
      destination = PATH_WAYPOINTS[group_state.waypoint_index],
      radius = 2,
      distraction = defines.distraction.none
    }
  elseif wreck and wreck.valid then
    group_state.group.set_command {
      type = defines.command.attack,
      target = wreck,
      distraction = defines.distraction.none
    }
  end

  group_state.group.start_moving()

  group_state.last_command_tick = game.tick
end

local function alloc_counts(total, weights)
  local result = {}
  local running_total = 0

  for index, entry in ipairs(weights) do
    local count
    if index == #weights then
      count = total - running_total
    else
      count = floor(total * entry.weight)
      running_total = running_total + count
    end

    if count > 0 then
      result[#result + 1] = {
        name = entry.name,
        count = count
      }
    end
  end

  return result
end

local function wave_weights(wave_number, is_boss)
  if wave_number <= 3 then
    return {
      {name = "small-biter", weight = 0.7},
      {name = "small-spitter", weight = 0.3}
    }
  end

  if wave_number <= 7 then
    return {
      {name = "small-biter", weight = 0.35},
      {name = "small-spitter", weight = 0.2},
      {name = "medium-biter", weight = 0.3},
      {name = "medium-spitter", weight = 0.15}
    }
  end

  if wave_number <= 12 then
    return {
      {name = "medium-biter", weight = 0.35},
      {name = "medium-spitter", weight = 0.2},
      {name = "big-biter", weight = is_boss and 0.3 or 0.2},
      {name = "big-spitter", weight = is_boss and 0.15 or 0.25}
    }
  end

  if wave_number <= 17 then
    return {
      {name = "medium-biter", weight = 0.2},
      {name = "medium-spitter", weight = 0.15},
      {name = "big-biter", weight = 0.35},
      {name = "big-spitter", weight = 0.2},
      {name = "behemoth-biter", weight = is_boss and 0.1 or 0.05},
      {name = "behemoth-spitter", weight = is_boss and 0.05 or 0.05}
    }
  end

  return {
    {name = "big-biter", weight = 0.35},
    {name = "big-spitter", weight = 0.25},
    {name = "behemoth-biter", weight = is_boss and 0.25 or 0.2},
    {name = "behemoth-spitter", weight = is_boss and 0.15 or 0.2}
  }
end

local function build_wave_batches(wave_number, player_count)
  local scale = player_scale_multiplier(player_count)
  local is_boss = BOSS_WAVES[wave_number] == true
  local base_units = floor((8 + wave_number * 4) * scale * (is_boss and 1.25 or 1))
  local batch_count = min(5, 1 + floor((wave_number - 1) / 5) + (is_boss and 1 or 0))
  local units_per_batch = max(6, floor(base_units / batch_count))
  local health_bonus = max(0, scale - 1) + (is_boss and 0.35 or 0)
  local batches = {}

  for batch_index = 1, batch_count do
    local weights = wave_weights(wave_number, is_boss and batch_index == batch_count)
    local units = alloc_counts(units_per_batch, weights)

    for _, unit in ipairs(units) do
      unit.extra_health_bonus = health_bonus
    end

    batches[#batches + 1] = {
      due_tick = game.tick + (batch_index - 1) * (is_boss and 4 * 60 or 5 * 60),
      total_count = units_per_batch,
      units = units
    }
  end

  return batches
end

local function start_next_wave()
  local state = get_state()
  if state.wave_number >= MAX_WAVE then
    return
  end

  state.wave_number = state.wave_number + 1
  state.phase = "spawning"
  state.active_players = count_active_players()
  state.current_wave_reward = reward_for_wave(state.wave_number, state.active_players)
  state.spawn_queue = build_wave_batches(state.wave_number, state.active_players)
  state.next_wave_tick = nil

  print_to_force({"biter-turret-defense.wave-start", state.wave_number})
  refresh_all_guis()
end

local function finish_victory()
  local state = get_state()
  if state.phase == "victory" then
    return
  end

  state.phase = "victory"
  state.next_wave_tick = nil
  game.set_win_ending_info {
    title = {"biter-turret-defense.victory-title"},
    message = {"biter-turret-defense.victory-message"},
    final_message = {"biter-turret-defense.victory-final"}
  }
  game.set_game_state {
    game_finished = true,
    player_won = true,
    can_continue = true
  }
  refresh_all_guis()
end

local function finish_defeat()
  local state = get_state()
  if state.phase == "defeat" then
    return
  end

  state.phase = "defeat"
  state.next_wave_tick = nil
  game.set_lose_ending_info {
    title = {"biter-turret-defense.defeat-title"},
    message = {"biter-turret-defense.defeat-message"},
    final_message = {"biter-turret-defense.defeat-final"}
  }
  game.set_game_state {
    game_finished = true,
    player_won = false,
    can_continue = false
  }
  refresh_all_guis()
end

local function finish_wave()
  local state = get_state()
  state.coins = state.coins + state.current_wave_reward

  print_to_force({
    "biter-turret-defense.wave-cleared",
    state.wave_number,
    state.current_wave_reward
  })

  if state.wave_number >= MAX_WAVE then
    finish_victory()
    return
  end

  state.phase = "intermission"
  state.next_wave_tick = game.tick + INTERMISSION_TICKS
  refresh_all_guis()
end

local function spawn_due_batches()
  local state = get_state()
  if #state.spawn_queue == 0 then
    if count_enemy_units() > 0 then
      state.phase = "combat"
    end
    return
  end

  local surface = get_surface()
  local remaining = {}

  for _, batch in ipairs(state.spawn_queue) do
    if batch.due_tick <= game.tick then
      local group = surface.create_unit_group {
        position = WAVE_SPAWN_POSITION,
        force = ENEMY_FORCE_NAME
      }

      if group and group.valid then
        local spawned = spawn_units_for_group(surface, group, batch)
        if spawned > 0 then
          local group_state = {
            group = group,
            waypoint_index = 1,
            last_command_tick = 0,
            last_position = clone_position(group.position),
            last_progress_tick = game.tick
          }
          issue_group_command(group_state)
          state.active_groups[group.unique_id] = group_state
        end
      end
    else
      remaining[#remaining + 1] = batch
    end
  end

  state.spawn_queue = remaining
  if #state.spawn_queue == 0 then
    state.phase = "combat"
  end
end

local function update_active_groups()
  local state = get_state()
  local wreck = get_wreck()

  for unique_id, group_state in pairs(state.active_groups) do
    local group = group_state.group
    if not (group and group.valid) then
      state.active_groups[unique_id] = nil
    else
      local members = group.members
      if #members == 0 then
        state.active_groups[unique_id] = nil
      else
        local position = group.position
        if group_state.last_position and distance_squared(position, group_state.last_position) >= 4 then
          group_state.last_position = clone_position(position)
          group_state.last_progress_tick = game.tick
        end

        local target = PATH_WAYPOINTS[group_state.waypoint_index]
        local reached_target = target and distance_squared(position, target) <= 4
        local finished_early = group.state == defines.group_state.finished and group_state.waypoint_index <= #PATH_WAYPOINTS
        local stalled = (game.tick - (group_state.last_progress_tick or game.tick)) >= (8 * 60)

        if reached_target then
          group_state.waypoint_index = group_state.waypoint_index + 1
          group_state.last_position = clone_position(position)
          group_state.last_progress_tick = game.tick
          issue_group_command(group_state)
        elseif not group.has_command or finished_early or stalled then
          if group_state.waypoint_index > #PATH_WAYPOINTS and not (wreck and wreck.valid) then
            state.active_groups[unique_id] = nil
          else
            issue_group_command(group_state)
          end
        end
      end
    end
  end
end

local function try_advance_wave_state()
  local state = get_state()

  if state.phase == "intermission" and state.next_wave_tick and game.tick >= state.next_wave_tick then
    start_next_wave()
    return
  end

  if state.phase == "spawning" or state.phase == "combat" then
    if #state.spawn_queue == 0 and count_enemy_units() == 0 and count_active_groups_with_members() == 0 then
      finish_wave()
    end
  end
end

local function purchase_unlock(player, unlock_id)
  local state = get_state()
  local unlock = next_unlock()

  if not unlock or unlock.id ~= unlock_id then
    return
  end

  if state.coins < unlock.cost then
    player.print({
      "biter-turret-defense.unlock-missing",
      unlock.cost - state.coins,
      unlock.caption
    })
    return
  end

  state.coins = state.coins - unlock.cost
  unlock_blockade(unlock.id)
  print_to_force({"biter-turret-defense.unlock-success", unlock.caption})
  refresh_all_guis()
end

local function initialize_runtime(rebuild_map, announce_intro)
  local state = get_state()
  local surface = create_arena(rebuild_map)
  sync_schema(surface)
  maintain_arena_visibility(surface)

  state.surface_name = surface.name
  configure_force(get_player_force())
  configure_enemy_force()

  if state.phase == "setup" then
    state.phase = "intermission"
    state.next_wave_tick = game.tick + INITIAL_DELAY_TICKS
    state.coins = 0
    state.wave_number = 0
    state.enemy_units = {}
    state.extra_health = {}
    state.active_groups = {}
    state.spawn_queue = {}
    state.active_players = count_active_players()
    state.starter_kits = {}
    state.personal_starter_enabled = true
  end

  for _, player in pairs(game.players) do
    prepare_player(player)
    if announce_intro then
      player.print({"biter-turret-defense.intro"})
    end
  end

  refresh_all_guis()
end

local function refund_item_to_player(player, entity)
  if not (player and player.valid and entity and entity.valid) then
    return
  end

  local products = entity.prototype.mineable_properties and entity.prototype.mineable_properties.products
  if not products then
    return
  end

  local inventory = player.get_main_inventory()
  if not inventory then
    return
  end

  for _, product in ipairs(products) do
    if product.type == "item" then
      local count = product.amount or 1
      local inserted = inventory.insert {
        name = product.name,
        count = count
      }
      local remainder = count - inserted
      if remainder > 0 then
        entity.surface.spill_item_stack {
          position = entity.position,
          stack = {name = product.name, count = remainder},
          enable_looted = false
        }
      end
      return
    end
  end
end

local function refund_item_to_robot(robot, stack_name, surface, position)
  if not (robot and robot.valid and stack_name) then
    if surface and position and stack_name then
      surface.spill_item_stack {
        position = position,
        stack = {name = stack_name, count = 1},
        enable_looted = false
      }
    end
    return
  end

  local inventory = robot.get_inventory(defines.inventory.robot_cargo)
  if inventory and inventory.insert {name = stack_name, count = 1} == 1 then
    return
  end

  robot.surface.spill_item_stack {
    position = position or robot.position,
    stack = {name = stack_name, count = 1},
    enable_looted = false
  }
end

local function handle_reserved_build(event)
  local entity = event.entity or event.created_entity
  if not (entity and entity.valid) then
    return
  end

  if not is_reserved_entity(entity) then
    return
  end

  local player = event.player_index and game.get_player(event.player_index) or nil
  refund_item_to_player(player, entity)
  if not player and event.stack and event.stack.valid_for_read then
    refund_item_to_robot(event.robot, event.stack.name, entity.surface, entity.position)
  end
  entity.destroy()

  if player then
    player.print({"biter-turret-defense.lane-blocked"})
  end
end

local function on_gui_click(event)
  local element = event.element
  if not (element and element.valid and element.name) then
    return
  end

  if element.name:sub(1, #GUI_UNLOCK_BUTTON_PREFIX) == GUI_UNLOCK_BUTTON_PREFIX then
    local unlock_id = element.name:sub(#GUI_UNLOCK_BUTTON_PREFIX + 1)
    local player = game.get_player(event.player_index)
    if player then
      purchase_unlock(player, unlock_id)
    end
  end
end

local function on_entity_died(event)
  local state = get_state()
  local entity = event.entity
  if not entity then
    return
  end

  if entity.unit_number and state.enemy_units[entity.unit_number] then
    state.enemy_units[entity.unit_number] = nil
    state.extra_health[entity.unit_number] = nil
  end

  if entity.unit_number and entity.unit_number == state.wreck_unit_number then
    finish_defeat()
  end
end

local function on_entity_damaged(event)
  local entity = event.entity
  if not (entity and entity.valid and entity.force and entity.force.name == ENEMY_FORCE_NAME and entity.unit_number) then
    return
  end

  local state = get_state()
  local remaining_bonus = state.extra_health[entity.unit_number]
  if not remaining_bonus or remaining_bonus <= 0 or entity.health == nil then
    return
  end

  local max_health = entity.max_health
  local current_health = max(entity.health, 0)
  local missing = max_health - current_health
  if missing <= 0 then
    return
  end

  local heal = min(missing, remaining_bonus)
  entity.health = entity.health + heal
  state.extra_health[entity.unit_number] = remaining_bonus - heal
end

local function on_tick_update()
  local state = get_state()
  maintain_arena_visibility(get_surface())

  if state.phase == "victory" or state.phase == "defeat" then
    refresh_all_guis()
    return
  end

  spawn_due_batches()
  update_active_groups()
  try_advance_wave_state()
  refresh_all_guis()
end

script.on_init(function()
  initialize_runtime(true, true)
end)

script.on_configuration_changed(function()
  initialize_runtime(not get_surface(), false)
end)

script.on_event(defines.events.on_player_created, function(event)
  local player = game.get_player(event.player_index)
  if player then
    prepare_player(player)
  end
end)

script.on_event(defines.events.on_player_joined_game, function(event)
  local player = game.get_player(event.player_index)
  if player then
    prepare_player(player)
  end
end)

script.on_event(defines.events.on_player_respawned, function(event)
  local player = game.get_player(event.player_index)
  if player then
    prepare_player(player)
  end
end)

script.on_event(defines.events.on_built_entity, handle_reserved_build)
script.on_event(defines.events.on_robot_built_entity, handle_reserved_build)
script.on_event(defines.events.script_raised_built, handle_reserved_build)
script.on_event(defines.events.script_raised_revive, handle_reserved_build)
script.on_event(defines.events.on_gui_click, on_gui_click)
script.on_event(defines.events.on_entity_died, on_entity_died)
script.on_event(defines.events.on_entity_damaged, on_entity_damaged)
script.on_event(defines.events.on_research_finished, refresh_all_guis)
script.on_nth_tick(UPDATE_INTERVAL, on_tick_update)
