require("windower_global_interfaces")

-- TODO: Document all TODOs in regards to Windower type declaration files

-- TODO: Should all type definitions be globally exposed? At the risk of polluting the global namespace, I think it does make sense

-- For everything to work properly, the following imports need to be added at the top of your main.tl file:
-- Note that "tables" needs to come last to avoid "type argument shadows previous declaration of 'T'" warnings.
-- require("lists")
-- require("sets")
-- require("tables")

require("windower_events")
require("windower_ffxi_info")
require("windower_mob_info")
require("windower_player_info")
require("windower_target")

global type Function = function(any...): any...

global record windower  
    --- TODO: summary
    -- str: Command to send. This function is used to send a command to Windower.
    -- This command is treated as if it were entered into the windower console, so no // prefix is necessary.
    send_command: function(str: string)

    --- Registers a function to execute whenever an event triggers.
    -- Returns the IDs of registered functions, which can be used to unregister them again (see unregister_event).
    -- event: string - Event name
    -- fn: function - Function to execute whenever the event is triggered
    register_event: function(event: WindowerEvent, fn: Function): {integer}

    --- Returns true if str matches pattern.
    -- str - Input string to match
    -- pattern - Pattern to match against
    -- Allowed tokens:
    -- ? matches any one character
    -- * matches arbitrary many characters
    -- | alternation, matches either the left of it or the right of it
    wc_match: function(str: string, pattern: string): boolean

    record ffxi
        --- Returns FFXI related info, such as day/weather and if the player is logged in. 
        get_info: function(): WindowerFfxiInfo
        
        --- Returns a list of IDs of all available key_items.
        get_key_items: function(): {integer}

        --- Returns a table containing mob information.
        get_mob_by_target: function(target: WindowerTarget): WindowerMobInfo

        --- Returns a table containing player info.
        get_player: function(): WindowerPlayerInfo
    end
end