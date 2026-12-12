require("tables_interfaces")

global type List<T>

--- A Set class for storing an unsorted array of unique elements.
-- Set<T> is internally constructed upon a BaseTTable<T>.
-- Note: Set<T> can be iterated over with my_set:it(). Indexing and thus use of pairs() is not intended.
global record Set<T> is IBaseTTable<T>
    where (getmetatable(self) as IWindowerClassMetatable).__class == "Set"

    metamethod __add: function(self, other_set: Set<T>): Set<T> -- __add = union()
    metamethod __eq: function(self, other_set: Set<T>): boolean -- __eq = equals()
    metamethod __le: function(self, other_set: Set<T>): boolean -- __le = subset()
    metamethod __lt: function(self, other_set: Set<T>): boolean -- __lt = ssubset()
    metamethod __mul: function(self, other_set: Set<T>): Set<T> -- __mul = intersection()
    metamethod __sub: function(self, other_set: Set<T>): Set<T> -- __sub = diff()
    metamethod __tostring: function(self): string               -- __tostring = tostring()
    metamethod __pow: function(self, other_set: Set<T>): Set<T> -- __pow = sdiff()

    --- Adds an element to the Set and returns it.
    add: function(self, element: T): Set<T>

    --- Concatenates all objects of the Set. Converts to a string, if not already so.
    concat: function(self, delimiter?: string): string

    --- Returns the number of elements in the Set that satisfy predicate.
    count: function(self, predicate: function(element: T): boolean): integer

    --- Returns a new Set that contains all items from self that are not in other_set.
    diff: function(self, other_set: Set<T>): Set<T>

    --- Searches for an element. If, instead of an element, a function is provided,
    -- will search for the first element to satisfy that function.
    find: function(self, predicate: T | function(element: T): boolean): T

    --- Returns a formatted string from the Set, e.g. S{1, 2, 3} will return "1, 2 and 3".
    -- trail is inserted between the last two elements. Defaults to "and".
    -- If the Set is empty, returns subsitute (or an empty string, if substitue is nil).
    format: function(self, trail?: EnumerableFormatTrail, subsitute?: string): string

    --- Returns a new Set that contains only elements that are in both self and other_set.
    intersection: function(self, other_set: Set<T>): Set<T>

    --- Iterates over the Set. This is mainly if you only care about the values, not the keys, e.g.
    -- for value in my_set:it() do ...
    it: function(self): (function(): T)

    --- Applies mapping_function to all values of the Set and returns the resulting Set.
    map: function<U>(self, mapping_function: function(element: T): U): Set<U>

    --- Calls clear() on self, then reassigns all entries from other_set to it and returns self.
    -- Use this to update a Set where all references to that Set should update as well.
    -- Caution: This is currently broken since it uses union() to create a new set instead of updating the old one.
    reassign: function(self, other_set: Set<T>): Set<T>

    --- Removes an element from the Set and returns it.
    remove: function(self, element: T): Set<T>

    --- Returns a new Set that contains only elements that are in either self or other_set (basically "self xor other_set").
    sdiff: function(self, other_set: Set<T>): Set<T>

    --- Returns a sorted List from the Set.
    -- The optional compare_function receives two arguments and must return true if the first argument should come first in the sorted array. 
    sort: function(self, compare_function?: function(first: T, second: T): boolean): List<T>

    --- Checks if self is a strict subset of other_set, i.e. if other_set contains all elements of self and has at least one more element that's not in self.
    ssubset: function(self, other_set: Set<T>): boolean

    --- Checks if self is a subset of other_set, i.e. if other_set contains all elements of self.
    subset: function(self, other_set: Set<T>): boolean

    --- Returns a stringified version of the Set.
    tostring: function(self): string    

    --- Returns a stringified version of the Set, formatted to be split vertically across multiple lines.
    tovstring: function(self): string

    --- Returns a new Set that contains all items from both self and other_set.
    union: function(self, other_set: Set<T>): Set<T>
end

--- Constructs a Set<T> from a given array.
-- Due to technical limitations, Teal currently cannot accept "t: {T} | List<T>" as a parameter type.
-- If you want to pass a List<T> into S(), use a typecast: S(list as {T}).
global S: function<T>(array: {T}): Set<T>