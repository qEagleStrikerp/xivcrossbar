require("tables_interfaces")

--- A List class for storing a sorted array of elements.
-- List<T> internally is internally constructed upon an IndexedTTable<T>
-- Supports negative indexing where counting begins from the last element:
-- e.g. l[-1] provides the last element.
-- Iterate over a List with list.it(), and access its length with list.n.
global record List<T> is IIndexedTTable<T>
    where (getmetatable(self) as IWindowerClassMetatable).__class == "List"

    metamethod __eq: function(self, other_list: List<T>): boolean  -- __eq = equals()
    metamethod __index: function(self, key: integer): T
    metamethod __newindex: function(self, key: integer, value: T)
    metamethod __tostring: function(self): string                  -- __tostring = tostring()

    --- The length of the List
    n: integer

    --- Splits a List into multiple Lists of fixed length.
    chunks: function(self, chunk_size: integer): List<List<T>>

    --- Returns a formatted string from the List, e.g. L{1, 2, 3} will return "1, 2 and 3".
    -- trail is inserted between the last two elements. Defaults to "and".
    -- If the List is empty, returns substitute (or an empty string, if substitue is nil).
    format: function(self, trail?: EnumerableFormatTrail, substitute?: string): string

    --- Inserts an element at the given index.
    insert: function(self, index: integer, element: T)

    --- Applies mapping_function to all values of the List and returns the resulting List.
    map: function<U>(self, mapping_function: function(element: T): U): List<U>

    --- Calls clear() on self, then reassigns all entries from other_list to it and returns self.
    -- Use this to update a List where all references to that List should update as well.
    reassign: function(self, other_list: List<T>): List<T>
    
    --- Removes the element at the given index and returns it.
    remove: function(self, index: integer): T

    --- Returns a stringified version of the List.
    tostring: function(self): string

    --- Returns the first element which satisfies element.attribute == value.
    with: function(self, attribute: string | number, value: any): T
end

--- Static List<T> functions.
global record list
    --- Returns a List of range n, e.g.
    -- list.range(5) → L{1, 2, 3, 4, 5}.
    range: function(n: integer): List<integer>

    --- Returns a List of range n and fills it with initial_value, e.g.
    -- list.range(5, "a") → L{"a", "a", "a", "a", "a"}.
    range: function<T>(n: integer, initial_value: T): List<T>
end

--- Constructs a List<T> from a given array.
-- Due to technical limitations, Teal currently cannot accept "t: {T} | Set<T>" as a parameter type.
-- If you want to pass a Set<T> into L(), use a typecast: L(set as {T}).
global L: function<T>(array: {T}): List<T>