--[[
Copyright © 2017, Ivaar
All rights reserved.

Redistribution and use in source and binary forms, with or without
modification, are permitted provided that the following conditions are met:

* Redistributions of source code must retain the above copyright
  notice, this list of conditions and the following disclaimer.
* Redistributions in binary form must reproduce the above copyright
  notice, this list of conditions and the following disclaimer in the
  documentation and/or other materials provided with the distribution.
* Neither the name of SkillChains nor the
  names of its contributors may be used to endorse or promote products
  derived from this software without specific prior written permission.

THIS SOFTWARE IS PROVIDED BY THE COPYRIGHT HOLDERS AND CONTRIBUTORS "AS IS" AND
ANY EXPRESS OR IMPLIED WARRANTIES, INCLUDING, BUT NOT LIMITED TO, THE IMPLIED
WARRANTIES OF MERCHANTABILITY AND FITNESS FOR A PARTICULAR PURPOSE ARE
DISCLAIMED. IN NO EVENT SHALL IVAAR BE LIABLE FOR ANY
DIRECT, INDIRECT, INCIDENTAL, SPECIAL, EXEMPLARY, OR CONSEQUENTIAL DAMAGES
(INCLUDING, BUT NOT LIMITED TO, PROCUREMENT OF SUBSTITUTE GOODS OR SERVICES;
LOSS OF USE, DATA, OR PROFITS; OR BUSINESS INTERRUPTION) HOWEVER CAUSED AND
ON ANY THEORY OF LIABILITY, WHETHER IN CONTRACT, STRICT LIABILITY, OR TORT
(INCLUDING NEGLIGENCE OR OTHERWISE) ARISING IN ANY WAY OUT OF THE USE OF THIS
SOFTWARE, EVEN IF ADVISED OF THE POSSIBILITY OF SUCH DAMAGE.
]]
-- Based on the original addon by:
-- _addon.author = 'Ivaar'
-- _addon.command = 'sc'
-- _addon.name = 'SkillChains'
-- _addon.version = '2.20.08.25'

-- TODO: rework the the file completely for better readability

-- TODO: can we globalize the buff cache?

-- TODO: Remove magic numbers

-- TODO: Remove the factory, make the file top level and restrict global-ness to local-ness where required

require("actions")
require("lists")
require("sets")
require("strings")
require("pack")
local res = require("resources")
local skills = require("libs/skillchain/skills")

local record SkillchainMagicBurstInfo
    Dark: boolean
    Earth: boolean
    Fire: boolean
    Ice: boolean
    Light: boolean
    Lightning: boolean
    Water: boolean
    Wind: boolean
end

local type SkillchainLvlProp = {integer, SkillchainProperty}

local record SkillchainChainingInfo
    lvl: integer

    Compression: SkillchainLvlProp
    Detonation: SkillchainLvlProp
    Impaction: SkillchainLvlProp
    Induration: SkillchainLvlProp
    Liquefaction: SkillchainLvlProp
    Reverberation: SkillchainLvlProp
    Scission: SkillchainLvlProp
    Transfixion: SkillchainLvlProp
    
    Distortion: SkillchainLvlProp
    Fragmentation: SkillchainLvlProp
    Fusion: SkillchainLvlProp
    Gravitation: SkillchainLvlProp

    Darkness: SkillchainLvlProp
    Light: SkillchainLvlProp

    Radiance: SkillchainLvlProp
    Umbra: SkillchainLvlProp
end

local record Skillchains
    get_skillchain_result: function(id: integer, resource: SkillsResource): SkillchainProperty
    get_is_magic_burst_eligible: function(id: integer, resource: SkillsResource): boolean
    get_skillchain_window: function(): number, number
    incoming_chunk: function(id: integer, data: string)
    job_change: function(job: integer)
    load: function()
    login: function()
    logout: function()
    prerender: function()
    zone_change: function()
end

local record PlayerInfo
    aeonic: SkillchainProperty
    job: string
    player: integer
end

local record ResonatingInfo
    active: {SkillchainProperty}
    delay: number
    times: number
    mb_window: number
    step: integer
    closed: boolean
end

local type BuffIdToStatusOrExpirationTime = {integer:(boolean | number)}

global enum SkillchainPropertyType
    "Magic_Burst"
    "Skillchain"
end

-- TODO: rename
local categories = S{
    'weaponskill_finish',
    'spell_finish',
    'job_ability',
    'mob_tp_finish',
    'avatar_tp_finish',
    'job_ability_unblinkable',
}

-- TODO: rename
-- Info about what elements resonate with a given skillchain
-- TODO: This could probably be improved by using Sets. That would also simplify the type.
local sc_elements: {SkillchainProperty:SkillchainMagicBurstInfo} = {
    Compression = {Dark=true},
    Detonation = {Wind=true},
    Impaction = {Lightning=true},
    Induration = {Ice=true},
    Liquefaction = {Fire=true},
    Reverberation = {Water=true},
    Scission = {Earth=true},
    Transfixion = {Light=true},
    
    Distortion = {Ice=true, Water=true},
    Fragmentation = {Wind=true, Lightning=true},
    Fusion = {Fire=true, Light=true},
    Gravitation = {Earth=true, Dark=true},

    Darkness = {Earth=true, Ice=true, Water=true, Dark=true},
    Light = {Fire=true, Wind=true, Lightning=true, Light=true},
    
    Radiance = {Fire=true, Wind=true, Lightning=true, Light=true},
    Umbra = {Earth=true, Ice=true, Water=true, Dark=true},
}

-- TODO: rename
-- Info about what skillchain can follow up on a given skillchain
local sc_info: {SkillchainProperty:SkillchainChainingInfo} = {
    Compression = {Transfixion={1,'Transfixion'}, Detonation={1,'Detonation'}, lvl=1},
    Detonation = {Compression={2,'Gravitation'}, Scission={1,'Scission'}, lvl=1},
    Impaction = {Liquefaction={1,'Liquefaction'}, Detonation={1,'Detonation'}, lvl=1},
    Induration = {Reverberation={2,'Fragmentation'}, Compression={1,'Compression'}, Impaction={1,'Impaction'}, lvl=1},
    Liquefaction = {Impaction={2,'Fusion'}, Scission={1,'Scission'}, lvl=1},
    Reverberation = {Induration={1,'Induration'}, Impaction={1,'Impaction'}, lvl=1},
    Scission = {Liquefaction={1,'Liquefaction'}, Reverberation={1,'Reverberation'}, Detonation={1,'Detonation'}, lvl=1},
    Transfixion = {Scission={2,'Distortion'}, Reverberation={1,'Reverberation'}, Compression={1,'Compression'}, lvl=1},

    Distortion = {Gravitation={3,'Darkness'}, Fusion={2,'Fusion'}, lvl=2},
    Fragmentation = {Fusion={3,'Light'}, Distortion={2,'Distortion'}, lvl=2},
    Fusion = {Fragmentation={3,'Light'}, Gravitation={2,'Gravitation'}, lvl=2},
    Gravitation = {Distortion={3,'Darkness'}, Fragmentation={2,'Fragmentation'}, lvl=2},

    Darkness = {Darkness={4,'Darkness'}, lvl=3},
    Light = {Light={4,'Light'}, lvl=3},

    Radiance = {lvl=4},
    Umbra = {lvl=4},
}

local function build_module(): Skillchains 
    local myself: Skillchains = {}

    local next_frame = os.clock()
    local targ_id: integer = nil
    local message_ids = S{110,185,187,317,802}
    local skillchain_ids = S{288,289,290,291,292,293,294,295,296,297,298,299,300,301,385,386,387,388,389,390,391,392,393,394,395,396,397,767,768,769,770}
    local buff_dur = {[163]=40,[164]=30,[470]=60}
    local info: PlayerInfo = {}
    local resonating: {integer:ResonatingInfo} = {} -- TODO: Rename to something better
    local buffs: {integer:BuffIdToStatusOrExpirationTime} = {} -- TODO: Rename to something better, or better yet, rework the boolean | Expiration time type altogether
    local is_logged_in = false

    if windower.ffxi.get_info().logged_in then
        if not info.job then
            local player = windower.ffxi.get_player()
            info.job = player.main_job
            info.player = player.id
            is_logged_in = true
        end
    end

    -- TODO: These don't match https://www.bg-wiki.com/ffxi/Chainbound_(Status)
    -- Is there something that needs to be udpated? If not, update this comment and explain the difference
    -- TODO: remove the List wrapper so that we can remove the later typecast so that apply_properties() always receives an array, not a List
    local chainbound: {integer: List<SkillchainProperty>} = {}
    chainbound[1] = L{'Compression','Liquefaction','Induration','Reverberation','Scission'}
    chainbound[2] = L{'Gravitation','Fragmentation','Distortion'} as List<SkillchainProperty> + chainbound[1]
    chainbound[3] = L{'Light','Darkness'} as List<SkillchainProperty> + chainbound[2]

    local function aeonic_prop(ability: SkillchainInfo, actor): {SkillchainProperty}
        -- Check aeonic property if the player has the correct weapon equipped. If another player uses an Aeonic weaponskill, it will not be recognized
        -- TODO: can we do something about this?
        if ability.aeonic and ability.weapon == info.aeonic and actor == info.player then
            return {ability.skillchain[1], ability.skillchain[2], ability.aeonic}
        end

        return ability.skillchain
    end

    -- Checks for Skillchain properties
    local function check_sc_props(old: {SkillchainProperty}, new: {SkillchainProperty}): integer, SkillchainProperty
        for k = 1, #old do
            local first = old[k]
            local combo = sc_info[first]

            for i = 1, #new do
                local second = new[i]
                local result = combo[second]

                if result then
                    return table.unpack(result)
                end

                if #old > 3 and combo.lvl == sc_info[second].lvl then
                    break
                end
            end
        end
    end

    -- Checks for Magic Burst properties
	local function check_burst_props(old: {SkillchainProperty}, new: {MagicBurstElement}): boolean
        for k = 1, #old do
            local first = old[k]
            local combo = sc_elements[first]

            for i = 1, #new do
                local second = new[i]
                local result = combo[second]

                if result then
                    return true
                end
            end
        end
    end

    -- TODO: restructure this to something better
    local function get_skillchain_or_magic_burst_result(id: integer, resource: SkillsResource, is_magic_burst: boolean): SkillchainProperty | boolean
        local result: SkillchainProperty | boolean = nil

        if (skills[resource] ~= nil and skills[resource][id] ~= nil) then
            local ability = skills[resource][id]

            local now = os.clock()
            local targ = windower.ffxi.get_mob_by_target('t')
            targ_id = targ and targ.id

            local reson = resonating[targ_id]

            if not reson then
                return nil
            end

            local sc_timer = reson.times - now
            local mb_timer = reson.mb_window - now

            if (targ and targ.hpp > 0 and not reson.closed) then
                -- if the action has a Magic Burst property, check if it can burst
                if is_magic_burst and ability is MagicBurstInfo and mb_timer > 0 and reson.step > 1 then
                    local can_burst = check_burst_props(reson.active, ability.element)

                    if can_burst then
                        result = true
                    end
                -- if the action has a Skillchain property, check if it can form a Skillchain
                elseif not is_magic_burst and ability is SkillchainInfo and sc_timer > 0 and now >= reson.delay then
                    local _lvl, prop = check_sc_props(reson.active, ability.skillchain)

                    if prop then
                        result = prop
                    end
                end
            end
        end

        return result
    end

    myself.get_skillchain_result = function(id: integer, resource: SkillsResource): SkillchainProperty, SkillchainPropertyType
        return get_skillchain_or_magic_burst_result(id, resource, false) as SkillchainProperty, "Skillchain"
    end

    myself.get_is_magic_burst_eligible = function(id: integer, resource: SkillsResource): boolean, SkillchainPropertyType
        return get_skillchain_or_magic_burst_result(id, resource, true) as boolean, "Magic_Burst"
    end

    myself.get_skillchain_window = function(): number, number
        local now = os.clock()
        local targ = windower.ffxi.get_mob_by_target('t')
        targ_id = targ and targ.id

        local reson = resonating[targ_id]

        if (reson) then
            local remaining_delay = reson.delay - now
            if (now >= reson.delay) then
                remaining_delay = 0
            end

            local remaining_window = reson.times - now

            return remaining_delay, remaining_window
        else
            return 0, 0
        end
    end

    myself.prerender = function()
        local now = os.clock()

        if now < next_frame then
            return
        end

        -- TODO: is 10x/s a good refresh rate?
        -- TODO: make 0.1 a constant defined somewhere at the top
        next_frame = now + 0.1

        for k, v in pairs(resonating) do
            if v.mb_window - now + 10 < 0 then
                resonating[k] = nil
            end
        end

        local targ = windower.ffxi.get_mob_by_target('t')
        targ_id = targ and targ.id
        local reson = resonating[targ_id]
        local timer = reson and (reson.times - now) or 0

        if targ and targ.hpp > 0 and timer > 0 and reson.closed then
            resonating[targ_id] = nil
        end
    end

    local function check_buff(t: BuffIdToStatusOrExpirationTime, i: integer): boolean
        local status_or_expiration_time = t[i]
        
        if status_or_expiration_time == true or (status_or_expiration_time is number and status_or_expiration_time - os.time() > 0) then
            return true
        end

        t[i] = nil
    end

    local function chain_buff(t: BuffIdToStatusOrExpirationTime): boolean
        local i = t[164] and 164 or t[470] and 470

        if i and check_buff(t, i) then
            t[i] = nil
            return true
        end

        return t[163] and check_buff(t, 163)
    end

    local function apply_properties(target: integer, properties: {SkillchainProperty}, delay: integer, step: integer, closed: boolean)
        local clock = os.clock()

        resonating[target] = {
            active=properties,
            delay=clock+delay,
            times=clock+delay+8-step,
            mb_window=clock+10,
            step=step,
            closed=closed,
        }

        if target == targ_id then
            next_frame = clock
        end
    end

    local function action_handler(original_action: ActionPackage, _modified_action: ActionPackage): ActionPackage
        local actionpacket = ActionPacket.new(original_action)
        local category = actionpacket:get_category_string()

        if not categories:contains(category) or original_action.param == 0 then
            return
        end

        -- TODO: remove the typecasts and actually do check the types and think about what happens if the types dont match

        local actor = actionpacket:get_id()
        local target = actionpacket:get_targets()()
        local action = target:get_actions()()
        local message_id = action:get_message_id()
        local add_effect = action:get_add_effect()
        local param, resource, action_id, _, conclusion = action:get_spell()
        local ability = skills[resource as SkillsResource] and skills[resource as SkillsResource][action_id as integer]

        if add_effect ~= nil and add_effect is ActionInstanceAdditionalEffect and conclusion and skillchain_ids:contains(add_effect.message_id) then
            local skillchain = (add_effect.animation as WindowerString):ucfirst()
            local level = sc_info[skillchain as SkillchainProperty].lvl
            local reson = resonating[target.id]
            local delay = ability and ability.delay or 3
            local step = (reson and reson.step or 1) + 1

            if level == 3 and reson and ability and ability is SkillchainInfo then
                level = check_sc_props(reson.active, aeonic_prop(ability, actor))
            end

            local closed = step > 5 or level == 4

            apply_properties(target.id, {skillchain as SkillchainProperty}, delay, step, closed)
        elseif ability and ability is SkillchainInfo and (message_ids:contains(message_id) or message_id == 2 and buffs[actor] and chain_buff(buffs[actor])) then
            apply_properties(target.id, aeonic_prop(ability, actor), ability.delay or 3, 1, nil)
        elseif message_id == 529 then
            apply_properties(target.id, chainbound[param as integer] as {SkillchainProperty}, 2, 1, false)
        elseif message_id == 100 and buff_dur[param as integer] then
            buffs[actor] = buffs[actor] or {}
            buffs[actor][param as integer] = buff_dur[param as integer] + os.time()
        end
    end

    myself.incoming_chunk = function(id: integer, data: string)
        if (is_logged_in) then
            if id == 0x29 and data:unpack('H', 25) == 206 and data:unpack('I', 9) == info.player then
                buffs[info.player][(data as WindowerPackString):unpack("H", 13) as integer] = nil
            elseif id == 0x63 and data:byte(5) == 9 then
                local set_buff = {}

                for n=1,32 do
                    local buff = data:unpack('H', n*2+7) as integer

                    if buff_dur[buff] or buff > 269 and buff < 273 then
                        set_buff[buff] = true
                    end
                end

                buffs[info.player] = set_buff
            end
        end
    end

    myself.job_change = function(job: integer)
        local job_string = res.jobs:with('id', job).english_short

        if job_string ~= info.job then
            info.job = job_string
        end
    end

    myself.zone_change = function()
        resonating = {}
    end

    myself.load = function()
        if windower.ffxi.get_info().logged_in then
            buffs[info.player] = {}
        end
    end

    myself.login = function()
        local player = windower.ffxi.get_player()
        info.job = player.main_job
        info.player = player.id
        is_logged_in = true
    end

    myself.logout = function()
        info = {}
        resonating = {}
        buffs = {}
        is_logged_in = false
    end

    ActionPacket.open_listener(action_handler)
    return myself
end

return build_module()
