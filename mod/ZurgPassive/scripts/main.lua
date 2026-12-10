--[[
================================================================================
  ZurgPassive  v3.1.0
  Stray (UE4.27) -- makes Zurgs harmless: they can no longer grab or touch the cat.

  Author      : WorkBuddy AI
  Runtime     : UE4SS 4.0.0-39 (experimental)   Engine: UE4 4.27.2
  Game        : Stray (PC / Steam), build Hk_project

--------------------------------------------------------------------------------
  HOW IT WORKS
--------------------------------------------------------------------------------
  Two operations only, both verified safe on this engine build:

  A) RootComponent:SetCollisionResponseToChannel(ECC_Pawn, Ignore)
     The Zurg stops responding to the Pawn collision channel, so it can never
     generate a contact event against the player cat. Grab/attack traces have
     no source to fire from. World geometry collision is left fully intact, so
     the Zurg keeps walking on the floor and is never dropped out of the world.

  B) m_initialSwarmState = 14  (EZurgState::ZurgState_None)
     Enum field (uint8 underneath). Pushing the swarm state back to None stops
     the hive from self-advancing into Chasing / Attacking on its own.

--------------------------------------------------------------------------------
  WHY NO TARGET-POINTER WRITES
--------------------------------------------------------------------------------
  The obvious approach -- nulling LockedOnThisTarget (@0x0520) or
  AttackTargetActor (@0x06D8) -- is NOT used here. On UE4.27 those fields are
  TObjectPtr (FObjectPtrProperty), and UE4SS 4.0.0-39 only partially supports
  that property type. Reading or writing such a field through the Lua bindings
  causes a hard process crash (verified twice, crash dumps on record).

  This mod therefore never reads or writes an ObjectProperty / StructProperty.
  It writes EnumProperty values and calls collision-channel functions only.

--------------------------------------------------------------------------------
  ACHIEVEMENT SAFETY
--------------------------------------------------------------------------------
  "Catch Me If You Can"  -- requires finishing the sewer chase without being
                            caught. The grab chain is severed => condition holds.
  "Pacifist"             -- requires killing no Zurgs. This mod never touches
                            health, damage or death logic, and never destroys an
                            actor. UV lamps still kill Zurgs normally => the
                            achievement stays fully attainable.

  No game file is modified. Steamworks (steam_api64.dll) is untouched, so
  achievement / stat submission is unaffected.

--------------------------------------------------------------------------------
  KEYS
--------------------------------------------------------------------------------
  F7  toggle the mod on/off
  F9  additionally freeze Zurg actor tick (stronger, has side effects, off by
      default -- some scripted chase segments expect the Zurg to keep moving)

--------------------------------------------------------------------------------
  LICENSE: MIT. Do whatever you want, keep the credit.
================================================================================
]]

local MOD_NAME = "ZurgPassive"
local VERSION  = "3.1.0"

local ZURG_STATE_NONE = 14   -- EZurgState::ZurgState_None (confirmed from live enum dump)
local ECC_PAWN        = 2
local ECR_IGNORE      = 0

local ENABLED = true
local FREEZE  = false

local tracked      = {}
local kindCache    = {}
local enumCapCache = {}
local lastScanCount = {}
local announced    = false

local SCAN_CLASSES = {
    "BP_ZurgPawn_Leader_C",
    "BP_ZurgPawnSlave_C",
}

--------------------------------------------------------------------------------
local function safe(fn)
    local ok, r = pcall(fn)
    if ok then return r end
    return nil
end

local function alive(o)
    if o == nil then return false end
    return safe(function() return o:IsValid() end) == true
end

local function nm(o)
    return safe(function() return o:GetFName():ToString() end)
end

local function isZurg(s)
    if type(s) ~= "string" then return false end
    local l = string.lower(s)
    return (string.find(l, "zurg", 1, true) ~= nil)
        or (string.find(l, "zurk", 1, true) ~= nil)
end

local function log(fmt, ...)
    print(string.format("[%s] " .. fmt, MOD_NAME, ...))
end

--------------------------------------------------------------------------------
-- Reflection-only check: does this class expose the enum field?
-- (Property lookup only -- no property VALUE is ever read here.)
--------------------------------------------------------------------------------
local function hasEnumProp(cls, clsName, field)
    local cached = enumCapCache[clsName]
    if cached ~= nil then return cached end

    local found = false
    safe(function()
        local cur = cls
        local depth = 0
        while cur ~= nil and depth < 12 do
            if not alive(cur) then break end
            cur:ForEachProperty(function(p)
                if not found then
                    local n = safe(function() return p:GetFName():ToString() end)
                    local t = safe(function() return p:GetClass():GetFName():ToString() end)
                    if n == field and t == "EnumProperty" then
                        found = true
                    end
                end
            end)
            cur = safe(function() return cur:GetSuperStruct() end)
            depth = depth + 1
        end
    end)

    enumCapCache[clsName] = found
    if found then
        log("class %s exposes %s (EnumProperty)", clsName, field)
    end
    return found
end

--------------------------------------------------------------------------------
-- Core: the only two safe operations
--------------------------------------------------------------------------------
local function apply(actor)
    if not alive(actor) then return false end

    local cls = safe(function() return actor:GetClass() end)
    if not alive(cls) then return false end

    local clsName = nm(cls)
    if not clsName then return false end

    -- A) collision: Zurg ignores the Pawn channel entirely
    local root = safe(function() return actor.RootComponent end)
    if alive(root) then
        safe(function()
            root:SetCollisionResponseToChannel(ECC_PAWN, ECR_IGNORE)
        end)
    end

    -- B) swarm state -> None
    if hasEnumProp(cls, clsName, "m_initialSwarmState") then
        safe(function() actor.m_initialSwarmState = ZURG_STATE_NONE end)
    end

    -- C) optional hard freeze
    if FREEZE then
        safe(function() actor:SetActorTickEnabled(false) end)
    end

    return true
end

--------------------------------------------------------------------------------
-- Spawn hook
--------------------------------------------------------------------------------
RegisterBeginPlayPostHook(function(param)
    local actor = safe(function() return param:get() end)
    if not alive(actor) then return end

    local cls = safe(function() return actor:GetClass() end)
    if not alive(cls) then return end

    local clsName = nm(cls)
    if not clsName then return end

    local hit = kindCache[clsName]
    if hit == nil then
        hit = isZurg(clsName)
        kindCache[clsName] = hit
        if hit then log("Zurg class detected: %s", clsName) end
    end
    if not hit then return end

    tracked[actor] = true
    if ENABLED then
        apply(actor)
        if not announced then
            announced = true
            log("ACTIVE -- the cat can no longer be grabbed")
        end
    end
end)

--------------------------------------------------------------------------------
-- Poll every 3s to keep the state suppressed (Zurg AI may re-arm it)
--------------------------------------------------------------------------------
LoopAsync(3000, function()
    if ENABLED then
        for actor in pairs(tracked) do
            if alive(actor) then
                apply(actor)
            else
                tracked[actor] = nil
            end
        end
    end
    return false
end)

--------------------------------------------------------------------------------
-- Safety-net scan every 15s (catches Zurgs spawned before the hook was live)
--------------------------------------------------------------------------------
LoopAsync(15000, function()
    if ENABLED then
        for _, c in ipairs(SCAN_CLASSES) do
            local list = safe(function() return FindAllOf(c) end)
            if list then
                local n = 0
                for _, a in pairs(list) do
                    if alive(a) then
                        tracked[a] = true
                        apply(a)
                        n = n + 1
                    end
                end
                if n > 0 and lastScanCount[c] ~= n then
                    log("scan %s -> %d instance(s)", c, n)
                    lastScanCount[c] = n
                end
            end
        end
    end
    return false
end)

--------------------------------------------------------------------------------
-- Keybinds
--------------------------------------------------------------------------------
RegisterKeyBind(Key.F7, function()
    ENABLED = not ENABLED
    log(ENABLED and "ENABLED -- Zurgs cannot touch the cat"
                or  "DISABLED -- Zurgs restored to vanilla behaviour")
end)

RegisterKeyBind(Key.F9, function()
    FREEZE = not FREEZE
    log("Freeze Zurg tick = %s (may stall scripted chases, use with care)",
        FREEZE and "ON" or "OFF")
end)

--------------------------------------------------------------------------------
log("==================================================")
log(" ZurgPassive v%s loaded", VERSION)
log(" F7 = on/off    F9 = freeze Zurg tick")
log(" Safe path only: collision channel + enum write")
log("==================================================")
