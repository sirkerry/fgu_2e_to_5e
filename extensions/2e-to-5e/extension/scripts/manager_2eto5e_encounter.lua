--
-- Converts a whole 2E Encounter/Battle's NPC list into 5E, by creating a
-- fresh 5E NPC record (via TwoEToFiveENpc.convertNpc, shared with the
-- single-NPC drop handler) for each linked 2E NPC, then rewiring the
-- source encounter's own npclist entries to point at the new records --
-- mirroring FG BX to OSE's dropenc.lua, which mutates the dragged
-- encounter's npclist in place rather than building a separate new battle
-- record. This works because battle.npclist (link/count/name) is a
-- generic CoreRPG structure shared identically by 2E and 5E.
--
function onInit()
end

-- Drop handler for the icon merged onto 5E's "battle" windowclass: drag a
-- 2E Encounter's shortcut onto any open battle window to convert every
-- NPC in it.
function onDrop(draginfo, nodeTargetBattle)
    if not draginfo.isType("shortcut") then
        return false;
    end
    local sClass, sRecord = draginfo.getShortcutData();
    local nodeSourceBattle = DB.findNode(sRecord);
    if not nodeSourceBattle then
        return false;
    end
    convertEncounter(nodeSourceBattle);
    return true;
end

function convertEncounter(nodeSourceBattle)
    local nodeNpcList = nodeSourceBattle.getChild("npclist");
    if not nodeNpcList then
        return;
    end

    for _, nodeEntry in pairs(nodeNpcList.getChildren()) do
        local nodeLinkField = nodeEntry.getChild("link");
        if nodeLinkField then
            local sLinkClass, sNpcPath = nodeLinkField.getValue();
            local nodeSourceNpc = sNpcPath and DB.findNode(sNpcPath);
            if nodeSourceNpc then
                local nodeNewNpc = createConvertedNpc(nodeSourceNpc);
                DB.setValue(nodeEntry, "link", "windowreference", sLinkClass, DB.getPath(nodeNewNpc));
                DB.setValue(nodeEntry, "name", "string", DB.getValue(nodeNewNpc, "name", ""));
            end
        end
    end
end

function createConvertedNpc(nodeSourceNpc)
    local nodeNpcRoot = DB.findNode("npc");
    local nodeNewNpc = nodeNpcRoot.createChild();
    TwoEToFiveENpc.convertNpc(nodeSourceNpc, nodeNewNpc);
    return nodeNewNpc;
end
