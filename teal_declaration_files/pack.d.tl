--- These expanded string functions are accessible by typecasting a string: my_string as WindowerPackString
global record WindowerPackString
    --- Packs the provided arguments "..."" into a binary string according to self and returns the result.
   pack: function(self, any...): string

   --- Unpacks the self according to format and returns all the unpacked results "...".
   -- Note that this does not return the next unread position in the string as the first value, unlike the original source.
   unpack: function(self, format: string, position?: integer): any...
end