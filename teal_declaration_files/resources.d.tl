-- Exclude name until we are completely finished so we can redirect all calls to english
-- TODO: in the end, check where we actually need to fetch name instead of english_name so we can display everything in the display language

require("tables_interfaces")

-- All Resource tables are internally constructed upon an IKeyedTTable<K, V>
global record Resource<K, V> is IKeyedTTable<K, V>
    where (getmetatable(self) as IWindowerClassMetatable).__class == "Resource"
    -- TODO: add metafunctions

    --- Applies mapping_function to all keys of the table and returns the resulting table.
    key_map: function<NewKey>(self, mapping_function: function(key: K): NewKey): Resource<NewKey, V>

    --- Applies mapping_function to all values of the table and returns the resulting table.
    map: function<NewValue>(self, mapping_function: function(element: V): NewValue): Resource<K, NewValue>
end

local interface ResourceInformation
    id: integer
    en: string
    english: string
    ja: string
    japanese: string
    --name: string -- TODO: Reactivate at the end
end

global enum ResourceKeyItemCategory
    "Abyssea"
    "Active Effects"
    "Claim Slips"
    "Geas Fete"
    "Magical Maps"
    "Mog Garden"
    "Mounts"
    "Permanent Key Items"
    "Temporary Key Items"
    "Voidwatch"
end

global record ResourceKeyItemInformation is ResourceInformation
    category: ResourceKeyItemCategory
end

global record ResourceJobInformation is ResourceInformation
    english_short: string
    ens: string
    japanese_short: string
    jas: string
end

global enum ResourceMountPrefix
    "/mount"
end

global record ResourceMountInformation is ResourceInformation
    endesc: string
    icon_id: integer
    jadesc: string
    prefix: ResourceMountPrefix
end

local record Resources
    -- TODO

    key_items: Resource<integer, ResourceKeyItemInformation>
    jobs: Resource<integer, ResourceJobInformation>
    mounts: Resource<integer, ResourceMountInformation>
end

global enum Resource
    -- TODO
    
    "items"
    "jobs"
    "job_abilities"
    "key_items"
    "monster_abilities"
    "mounts"
    "spells"
    "weapon_skills"
end

return Resources