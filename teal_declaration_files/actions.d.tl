-- TODO: add missing documentation

require("resources")

global record ActionPackage
    -- TODO

    param: integer
end

global enum ActionPacketCategory
    "avatar_tp_finish"
    "casting_begin"
    "item_begin"
    "item_finish"
    "job_ability"
    "job_ability_run"
    "job_ability_unblinkable"
    "melee"
    "mob_tp_finish"
    "ranged_begin"
    "ranged_finish"
    "spell_finish"
    "weaponskill_begin"
    "weaponskill_finish"
    "unknown"
end

global enum ActionInstanceAdditionalEffectAnimation
    "enaero"
    "enaspir"
    "enblind"
    "enblizzard"
    "endark"
    "endrain"
    "enfire"
    "enhaste"
    "enlight"
    "enpetrify"
    "enstone"
    "enthunder"
    "enwater"

    "compression"
    "darkness"
    "detonation"
    "distortion"
    "fragmentation"
    "fusion"
    "gravitation"
    "impaction"
    "induration"
    "light"
    "liquefaction"
    "radiance"
    "reverberation"
    "scission"
    "transfixion"
    "umbra"
end

global enum ActionInstanceAdditionalEffectEffect
    -- Currently empty
end

global record ActionInstanceConclusion
    -- TODO
end

global record ActionInstanceAdditionalEffect
    animation: ActionInstanceAdditionalEffectAnimation | integer
    effect: ActionInstanceAdditionalEffectEffect | integer
    param: integer
    message_id: integer
    conclusion: ActionInstanceConclusion | boolean
end

global record ActionInstance
    -- TODO

    get_add_effect: function(self): ActionInstanceAdditionalEffect | boolean

    get_message_id: function(self): integer

    --- Gets the spell for the action
    -- returns param, resource, spell_id, interruption, conclusion
    get_spell: function(self): integer | boolean, Resource | boolean, integer | boolean, boolean, ActionInstanceConclusion | boolean
end

global record ActionTargetInstance
    -- TODO

    id: integer

    -- Returns an iterator for this target's actions
    get_actions: function(self): (function(): ActionInstance)
end

global record ActionPacketInstance
    raw: ActionPackage

    get_category_string: function(self): ActionPacketCategory

    --- Returns the id of the actor
    get_id: function(self): integer

    --- Returns an iterator for this actionpacket's targets
    get_targets: function(self): (function(): ActionTargetInstance)
end

global type ActionPacketListener = function(original_action: ActionPackage, modified_action: ActionPackage): ActionPackage

global record ActionPacket
    new: function(a: ActionPackage): ActionPacketInstance
    
    --- Opens a listener event for the action packet at the incoming chunk level before modifications.
    -- Passes in the documented act structures for the original and modified packets.
    -- If a table is returned, the library will treat it as a modified act table and recompose the packet string from it.
    -- If an invalid act table is passed, it will silently fail to be returned.
    open_listener: function(callback: ActionPacketListener): integer
end
