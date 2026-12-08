global enum WindowerClass
    "List"
    "Set"
    "Table"
end

--- Use this if you need to access the __class property of a metatable defined in one of the Windower libraries
global interface ClassMetatable
    __class: WindowerClass
end

global enum EnumerableFormatTrail
    "and"       -- A, B and C
    "or"        -- A, B or C
    "list"      -- A, B, C
    "csv"       -- A,B,C
    "oxford"    -- A, B, and C
    "oxford or" -- A, B, or C
end