--
-- Pure conversion functions for the 2E -> 5E quick-conversion formula.
-- Confirmed by two independent sources (the official Wizards
-- "Conversions to 5th Edition D&D" quick-conversion section, and a pasted
-- excerpt matching it exactly):
--   AC(5E)        = 19 - AC(2E), capped at 22
--   Attack bonus  = HD/2 + 2, capped at +12
--   Save DC       = 8 + HD/2, capped at 20
-- HP has no formula in any source -- copied verbatim by the caller.
--
-- CR/XP and Speed conversion come from a community "2E to 5E simple
-- conversion guidelines" doc (mirrored as a gist by petersgiles), used
-- because the quick formula alone leaves cr/xp unset (5E requires both,
-- with no auto-lookup between them) and leaves speed in 2E's rate scale
-- (meaningless in 5E's feet convention).
--
-- No FGU globals (DB, ActionsManager, etc.) are referenced here -- this
-- file only defines pure functions, so it can be loaded and tested with a
-- bare luajit interpreter, same as table-keepdrop's splitPool.
--

function onInit()
end

--
-- Core quick-conversion formulas
--

function acConvert(nAC2E)
    return math.min(19 - nAC2E, 22)
end

function attackBonus(nHD)
    return math.min(math.floor(nHD / 2) + 2, 12)
end

function saveDC(nHD)
    return math.min(8 + math.floor(nHD / 2), 20)
end

-- Extracts the leading integer Hit Dice count from a 2E hit-dice string,
-- e.g. "8+3" -> 8, "1-1" -> 1, "9d10+27" -> 9, "3" -> 3.
function parseHD(sHD)
    if not sHD then
        return 0;
    end
    local sCount = tostring(sHD):match("^(%d+)");
    return tonumber(sCount) or 0;
end

--
-- Damage dice helpers
--

-- Parses a dice-notation string into (count, size): "1d6" -> 1,6;
-- "2d8" -> 2,8; a bare die type "d6" -> 1,6 (implicit count of 1).
function parseDiceExpr(s)
    if not s then
        return nil, nil;
    end
    local sCount, sSize = tostring(s):match("^(%d*)d(%d+)$");
    if not sSize then
        return nil, nil;
    end
    local nCount = tonumber(sCount);
    if not nCount or nCount < 1 then
        nCount = 1;
    end
    return nCount, tonumber(sSize);
end

function formatDamageDice(nCount, nSize)
    return tostring(nCount) .. "d" .. tostring(nSize);
end

-- Standard 5E stat-block average-damage convention: sum the per-die
-- average ((size+1)/2), multiply by count, floor once at the end, then
-- add the flat bonus -- not floor-per-die-then-sum.
function averageDamage(nCount, nSize, nBonus)
    local nAvg = math.floor(nCount * (nSize + 1) / 2);
    return nAvg + (nBonus or 0);
end

--
-- Speed conversion: 2E movement rate -> 5E feet.
-- Rate <= 12: divide by 3, multiply by 10, round to nearest 10.
-- Rate > 12: multiply by 2, round to nearest 10.
--
function convertSpeedValue(nRate)
    local nFeet;
    if nRate <= 12 then
        nFeet = (nRate / 3) * 10;
    else
        nFeet = nRate * 2;
    end
    return math.floor(nFeet / 10 + 0.5) * 10;
end

local SPEED_TYPE_NAMES = {
    ["Fl"] = "fly",
    ["Sw"] = "swim",
    ["Br"] = "burrow",
    ["Cl"] = "climb",
};

-- Parses a 2E speed string (e.g. "12", "9, Fl 21", "Fl 18 (B)") into a list
-- of { sType = nil|"fly"|"swim"|"burrow"|"climb", nRate = N } entries.
-- sType == nil is the base/ground rate. "Wb" (web-walking) has no numeric
-- 5E equivalent (it's the Web Walker trait, not a speed) so is skipped --
-- a known simplification, noted in the README.
function parseSpeed2E(sSpeed)
    local aResult = {};
    if not sSpeed then
        return aResult;
    end
    for sToken in tostring(sSpeed):gmatch("[^,]+") do
        sToken = sToken:gsub("^%s+", ""):gsub("%s+$", "");
        local sPrefix, sNum = sToken:match("^(%a+)%s*(%d+)");
        if sPrefix and SPEED_TYPE_NAMES[sPrefix] then
            table.insert(aResult, { sType = SPEED_TYPE_NAMES[sPrefix], nRate = tonumber(sNum) });
        elseif sPrefix == "Wb" then
            -- Web Walker trait, not a numeric speed -- skipped.
        else
            local nBareNum = tonumber(sToken:match("^(%d+)"));
            if nBareNum then
                table.insert(aResult, { sType = nil, nRate = nBareNum });
            end
        end
    end
    return aResult;
end

-- Converts a parsed 2E speed list into a 5E-style speed string,
-- e.g. { {nRate=9}, {sType="fly",nRate=21} } -> "30 ft., fly 40 ft."
function formatSpeed5E(aParsedSpeed)
    local aParts = {};
    for _, v in ipairs(aParsedSpeed) do
        local nFeet = convertSpeedValue(v.nRate);
        if v.sType then
            table.insert(aParts, v.sType .. " " .. nFeet .. " ft.");
        else
            table.insert(aParts, nFeet .. " ft.");
        end
    end
    if #aParts == 0 then
        return "30 ft.";
    end
    return table.concat(aParts, ", ");
end

--
-- CR <-> XP
--

-- Standard published 5E CR->XP table (Dungeon Master's Guide).
local CR_TO_XP = {
    ["0"] = 10, ["1/8"] = 25, ["1/4"] = 50, ["1/2"] = 100,
    ["1"] = 200, ["2"] = 450, ["3"] = 700, ["4"] = 1100,
    ["5"] = 1800, ["6"] = 2300, ["7"] = 2900, ["8"] = 3900,
    ["9"] = 5000, ["10"] = 5900, ["11"] = 7200, ["12"] = 8400,
    ["13"] = 10000, ["14"] = 11500, ["15"] = 13000, ["16"] = 15000,
    ["17"] = 18000, ["18"] = 20000, ["19"] = 22000, ["20"] = 25000,
    ["21"] = 33000, ["22"] = 41000, ["23"] = 50000, ["24"] = 62000,
    ["25"] = 75000, ["26"] = 90000, ["27"] = 105000, ["28"] = 120000,
    ["29"] = 135000, ["30"] = 155000,
};

function xpFromCr(sCR)
    return CR_TO_XP[sCR] or 0;
end

-- 2E XP -> 5E CR estimator (community "2E to 5E simple conversion
-- guidelines" Appendix 1). Each threshold is the *upper bound* of 2E XP
-- for that CR; beyond CR 8 there's no published table, so it extrapolates
-- at +1 CR per +1000 XP as the source guide itself suggests.
local XP_TO_CR_THRESHOLDS = {
    { nMaxXP = 7, sCR = "0" },
    { nMaxXP = 35, sCR = "1/8" },
    { nMaxXP = 120, sCR = "1/4" },
    { nMaxXP = 270, sCR = "1/2" },
    { nMaxXP = 420, sCR = "1" },
    { nMaxXP = 650, sCR = "2" },
    { nMaxXP = 1400, sCR = "3" },
    { nMaxXP = 2000, sCR = "4" },
    { nMaxXP = 4000, sCR = "5" },
    { nMaxXP = 6000, sCR = "6" },
    { nMaxXP = 7000, sCR = "7" },
    { nMaxXP = 8000, sCR = "8" },
};

function crFromXp(nXP)
    for _, v in ipairs(XP_TO_CR_THRESHOLDS) do
        if nXP <= v.nMaxXP then
            return v.sCR;
        end
    end
    local nExtraCR = math.ceil((nXP - 8000) / 1000);
    return tostring(8 + nExtraCR);
end
