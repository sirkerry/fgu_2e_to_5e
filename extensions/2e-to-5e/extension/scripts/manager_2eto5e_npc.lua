--
-- Converts a single 2E NPC record's fields onto a 5E NPC node, using the
-- quick-conversion formulas/tables in TwoEToFiveEConvert (manager_2eto5e_convert.lua).
-- convertNpc() is also called by manager_2eto5e_encounter.lua for each NPC
-- in a converted encounter, so the field-mapping logic lives in exactly
-- one place.
--
function onInit()
end

local ABILITY_NAMES = { "strength", "dexterity", "constitution", "intelligence", "wisdom", "charisma" };

-- Drop handler for the icon merged onto 5E's "npc" windowclass: drag a 2E
-- NPC's shortcut onto an open 5E NPC record to convert the 2E stats onto it.
function onDrop(draginfo, nodeTarget)
    if not draginfo.isType("shortcut") then
        return false;
    end
    local sClass, sRecord = draginfo.getShortcutData();
    local nodeSource = DB.findNode(sRecord);
    if not nodeSource then
        return false;
    end
    convertNpc(nodeSource, nodeTarget);
    return true;
end

function convertNpc(nodeSource, nodeTarget)
    local sName = DB.getValue(nodeSource, "name", "");
    local nAC2E = tonumber(DB.getValue(nodeSource, "ac", 9)) or 9;
    local nHP = tonumber(DB.getValue(nodeSource, "hp", 0)) or 0;
    local sHD = DB.getValue(nodeSource, "hitDice", "");
    if sHD == "" then
        sHD = DB.getValue(nodeSource, "hd", "1");
    end
    local nHD = TwoEToFiveEConvert.parseHD(sHD);
    local sSize = DB.getValue(nodeSource, "size", "Medium");
    local sAlignment = DB.getValue(nodeSource, "alignment", "");
    local sSpeed2E = DB.getValue(nodeSource, "speed", "");
    local nXP2E = tonumber(DB.getValue(nodeSource, "xp", 0)) or 0;

    DB.setValue(nodeTarget, "name", "string", sName);
    DB.setValue(nodeTarget, "ac", "number", TwoEToFiveEConvert.acConvert(nAC2E));
    DB.setValue(nodeTarget, "hp", "number", nHP);
    DB.setValue(nodeTarget, "hd", "string", sHD);
    DB.setValue(nodeTarget, "size", "string", string.lower(sSize));
    DB.setValue(nodeTarget, "alignment", "string", sAlignment);
    DB.setValue(nodeTarget, "speed", "string",
        TwoEToFiveEConvert.formatSpeed5E(TwoEToFiveEConvert.parseSpeed2E(sSpeed2E)));

    local sCR = TwoEToFiveEConvert.crFromXp(nXP2E);
    DB.setValue(nodeTarget, "cr", "string", sCR);
    DB.setValue(nodeTarget, "xp", "number", TwoEToFiveEConvert.xpFromCr(sCR));

    for _, sAbility in ipairs(ABILITY_NAMES) do
        local nScore = tonumber(DB.getValue(nodeSource, "abilities." .. sAbility .. ".base", 10)) or 10;
        DB.setValue(nodeTarget, "abilities." .. sAbility .. ".score", "number", nScore);
    end

    local tToken = DB.getValue(nodeSource, "token");
    if tToken then
        DB.setValue(nodeTarget, "token", "token", tToken);
    end

    convertActions(nodeSource, nodeTarget, nHD);
end

-- Reads 2E's weaponlist/damagelist and generates 5E's free-text NPC action
-- descriptions (5E stores no discrete attack-bonus/damage fields on NPC
-- actions -- PowerManager.parseNPCPower regex-parses this exact phrasing
-- at roll time). Damage dice/bonus/type are copied verbatim from 2E (no
-- die-size adjustment, matching the quick-conversion's approximate scope).
-- v1 always emits a melee "reach 5 ft." attack -- ranged-weapon detection
-- from 2E data is a known simplification, noted in the README.
function convertActions(nodeSource, nodeTarget, nHD)
    local nodeWeaponList = nodeSource.getChild("weaponlist");
    if not nodeWeaponList then
        return;
    end

    local nAttackBonus = TwoEToFiveEConvert.attackBonus(nHD);

    for _, nodeWeapon in pairs(nodeWeaponList.getChildren()) do
        local sWeaponName = DB.getValue(nodeWeapon, "name", "Attack");
        local nodeDamageList = nodeWeapon.getChild("damagelist");
        if nodeDamageList then
            for _, nodeDamage in pairs(nodeDamageList.getChildren()) do
                local aDice = DB.getValue(nodeDamage, "dice", {});
                local nBonus = tonumber(DB.getValue(nodeDamage, "bonus", 0)) or 0;
                local sType = DB.getValue(nodeDamage, "type", "");
                if sType == "" then
                    sType = "bludgeoning";
                end

                local _, nSize = TwoEToFiveEConvert.parseDiceExpr(aDice[1] or "d6");
                nSize = nSize or 6;
                local nCount = math.max(#aDice, 1);

                local sDiceStr = TwoEToFiveEConvert.formatDamageDice(nCount, nSize);
                local nAvg = TwoEToFiveEConvert.averageDamage(nCount, nSize, nBonus);

                local sBonusPart = "";
                if nBonus > 0 then
                    sBonusPart = " + " .. nBonus;
                elseif nBonus < 0 then
                    sBonusPart = " - " .. math.abs(nBonus);
                end

                local sDesc = string.format(
                    "Melee Weapon Attack: +%d to hit, reach 5 ft., one target. Hit: %d (%s%s) %s damage.",
                    nAttackBonus, nAvg, sDiceStr, sBonusPart, sType
                );

                local nodeActions = nodeTarget.createChild("actions");
                local nodeAction = nodeActions.createChild();
                DB.setValue(nodeAction, "name", "string", sWeaponName);
                DB.setValue(nodeAction, "desc", "string", sDesc);
            end
        end
    end
end
