-- WindowerMobInfoModels:
-- 1: integer (base model)
-- 2: integer (head equipment)
-- 3: integer (body equipment)
-- 4: integer (hands equipment)
-- 5: integer (legs equipment)
-- 6: integer (feet equipment)
-- 7: integer (main equipment)
-- 8: integer (sub equipment)
-- 9: integer (ranged equipment)

global record WindowerMobInfo
    name: string
    claim_id: integer
    distance: number
    facing: number
    heading: number
    hpp: integer
    id: integer
    is_npc: boolean
    entity_type: integer
    spawn_type: integer
    model_size: number
    model_scale: number
    models: {integer} -- see WindowerMobInfoModels above
    speed: number
    speed_base: number
    animation_speed: number
    race: number  
    status: integer
    index: integer
    x: number
    y: number
    z: number
    target_index: number -- only valid for PCs
    fellow_index: number -- only valid for PCs
    pet_index: number  
    tp: number -- only valid for pets - May not exist?
    mpp: number -- only valid for pets - May not exist?
    charmed: boolean
    in_party: boolean
    in_alliance: boolean
    valid_target: boolean
end