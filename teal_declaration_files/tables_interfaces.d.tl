global type Set<T>

--- tables.lua as well as functions.lua are unfortunately messy files that contain functions that may or may not work, depending on
-- what kind of Table you are using. Therefore, the interfaces were split in order to properly restrict use cases. The hierarchy is as follows:
-- functions.lua defines operations that are available for all tables. These are split across IExtendedBaseTable<T>, IExtendedIndexedTable<T> and IExtendedKeyedTable<K, V>.
-- tables.lua defines the TTable class. Its functions are split across IBaseTTable<T>, IIndexedTTable<T> and IKeyedTTable<K, V>.
-- IExtendedBaseTable<T> and IBaseTTable<T> contain functions that work for all kinds of tables.
-- IExtendedIndexedTable<T> and IIndexedTTable<T> contain functions that work for tables that wrap an array.
-- IExtendedKeyedTable<K, V> and IKeyedTTable<K, V> contain functions that work for tables that wrap a dictionary.
-- Set<T> inherits from IBaseTTable<T>. List<T> inherits from IIndexedTTable<T>.
-- TTableMap<K, V> is a concrete implementation of IKeyedTTable<K, V> intended to wrap a Map<K, V>. It is the only table type that can be constructed with T{}.
-- All functions are split so that Liskov substitution is always fulfilled. If a parent interface defines a function, it guarantees that the child supports it.
-- E.g. it() is not available on IBaseTTable because its return type differs across TTableMap, Set and List.
-- Also note that all recursive APIs are not exposed, as they cannot be safely checked with Teal.
-- Nillability is currently not supported by Teal, so for now, you'll have to manually check for nil.
--
--            IBaseTTable<T> → Set<T>
--              ↓      ↓
-- IIndexedTTable<T>   IKeyedTTable<K, V>
--        ↓                 ↓
--     List<T>         TTableMap<K, V>

--- These functions come from the functions.lua file and are available on all tables.
global interface IExtendedBaseTable<T>
    --- Return true if predicate evaluates to true for all elements of the table.
    all: function(self, predicate: function(element: T): boolean): boolean 

    --- Return true if predicate evaluates to true for at least one element of the table.
    any: function(self, predicate: function(element: T): boolean): boolean

    --- Returns a table with all elements from self for which predicate evaluates to true.
    filter: function<Self is IExtendedBaseTable<T>>(self: Self, predicate: function(element: T): boolean): Self

    --- Applies mapping_function to all values of the table and returns the resulting table.
    map: function<U>(self, mapping_function: function(element: T): U): IExtendedBaseTable<U>
end

--- These functions come from the functions.lua file and are available on all tables that wrap an array.
global interface IExtendedIndexedTable<T> is IExtendedBaseTable<T>
    --- Iterates over the table. This is mainly if you only care about the values, not the keys, e.g.
    -- for value in my_table:it() do ...
    it: function(self): (function(): (T, integer))

    --- Returns the result of applying reducer_function to the first two elements of the table, then again on the result and the next element from the table,
    -- until all elements are accumulated.
    -- e.g. if reducer_function returns accumulator + next, reduce() will add up all elements of the Table.
    -- initial_value is an optional initial value to be used. If provided, initial_value and t[1] will be passed into reducer_function first, otherwise t[1] and t[2].
    -- Note that this currently contains a bug where false and nil cannot be used as the value of initial_value.
    reduce: function(self, reducer_function: function(accumulator: T, next: T): T): T
    reduce: function<U>(self, reducer_function: (function(accumulator: U, next: T): U), initial_value: U): U
end

--- These functions come from the functions.lua file and are available on all tables that wrap a dictionary.
global interface IExtendedKeyedTable<K, V> is IExtendedBaseTable<V>
    -- Iterates over the Table. This is mainly if you only care about the values, not the keys, e.g.
    -- for value in my_table:it() do ...
    it: function(self): (function(): V, K)    

    --- Returns a table with all elements from self for whose key predicate evaluates to true.
    key_filter: function<Self is IExtendedKeyedTable<K, V>>(self: Self, predicate: function(key: K): boolean): Self

    --- Applies predicate to all keys of the table, and returns the resulting table.
    key_map: function<NewKey>(self, predicate: function(key: K): NewKey): IExtendedKeyedTable<NewKey, V>
end

--- These functions come from the tables.lua TTable class and are available on all TTables.
global interface IBaseTTable<T> is IExtendedBaseTable<T>
    --- Removes all elements.
    clear: function<Self is IBaseTTable<T>>(self: Self): Self

    --- Returns true if the Table contains search_value.
    contains: function(self, search_value: T): boolean

    --- Returns a copy of the table.
    copy: function<Self is IBaseTTable<T>>(self: Self): Self

    --- Check if table is empty.
    empty: function(self): boolean

    --- Returns true if all key-value pairs in other_table equal all key-value pairs in self.
    equals: function<Self is IBaseTTable<T>>(self: Self, other_table: Self): boolean

    --- Returns the number of elements in the table.
    length: function(self): integer
end

--- These functions come from the tables.lua TTable class and are available on all TTables that wrap an array.
global interface IIndexedTTable<T> is IExtendedIndexedTable<T>, IBaseTTable<T>
    metamethod __add: function<Self is IIndexedTTable<T>>(self: Self, other_table: Self): Self -- __add() = extend()

    --- Appends value at the end of the table.
    append: function<Self is IIndexedTTable<T>>(self, value: T): Self

    --- Concatenates all objects of a table. Converts to a string, if not already so.
    -- Optionally specify "from" and "to" to restrict the concatenation to a certain range.
    concat: function(self, delimiter?: string, from?: integer, to?: integer): string

    --- Returns the number of element in the table that satisfy predicate. If predicate is not a function, counts the number of occurrences of predicate.
    count: function(self, predicate: T | function(element: T): boolean): integer

    --- Appends another indexed TTable at the end of the table.
    extend: function<Self is IIndexedTTable<T>>(self: Self, other_table: Self): Self

    --- Searches for an element. If, instead of an element, a function is provided,
    -- will search for the first element to satisfy that function.    
    find: function(self, predicate: T | function(element: T): boolean): integer, T

    --- Returns the first element of the table.
    first: function(self): T

    --- Returns the last element of the table.
    last: function(self): T

    --- Sum up all elements of the table and return the result.
    mult: function(self: IIndexedTTable<number>): number
    --- Sum up all elements of the table and return the result.
    mult: function(self: IIndexedTTable<integer>): integer

    --- Returns the minimum element of the table.
    min: function(self: IIndexedTTable<number>): number
    --- Returns the minimum element of the table.
    min: function(self: IIndexedTTable<integer>): integer

    --- Returns the maximum element of the table.
    max: function(self: IIndexedTTable<number>): number
    --- Returns the maximum element of the table.
    max: function(self: IIndexedTTable<integer>): integer

    --- Returns a new table where all items are in reverse order.
    reverse: function<Self is IIndexedTTable<T>>(self: Self): Self

    --- Concatenates all objects of a table with a whitespace in between. Converts to a string, if not already so.
    -- Optionally specify "from" and "to" to restrict the concatenation to a certain range.
    sconcat: function(self, from?: integer, to?: integer): string

    --- Returns a partial table sliced from self, equivalent to self[x:y] in certain languages.
    -- Negative indices will be used to access the table from the other end.
    slice: function<Self is IIndexedTTable<T>>(self: Self, from: integer, to: integer): Self

    --- Replaces self[from, to] with the contents of other_table and returns the resulting table.
    -- Caution: currently contains a bug that always returns nil when used on a TTable.
    -- Caution: currently throws not yet implemented exception when used on List<T>.
    splice: function<Self is IIndexedTTable<T>>(self: Self, from: integer, to: integer, other_table: Self): Self

    --- Returns a sorted table.
    -- The optional compare_function receives two arguments and must return true if the first argument should come first in the sorted table. 
    sort: function<Self is IIndexedTTable<T>>(self: Self, compare_function?: function(first: T, second: T): boolean): Self

    --- Multiply all elements of the table and return the result.
    sum: function(self: IIndexedTTable<number>): number
    --- Multiply all elements of the table and return the result.
    sum: function(self: IIndexedTTable<integer>): integer

    --- Returns table elements as a list of values. Optionally takes a variable number of parameters that specify which indices to unpack.
    unpack: function(self, ...: integer): T...
end

--- These functions come from the tables.lua TTable class and are available on all TTables that wrap a dictionary.
global interface IKeyedTTable<K, V> is IExtendedKeyedTable<K, V>, IBaseTTable<V>
    metamethod __index: function(self, key: K): V

    --- Merges two dictionary tables and returns the result. Keys from other_table will not overwrite existing keys.
    amend: function<Self is IKeyedTTable<K, V>>(self: Self, other_table: Self): Self

    --- Returns true if the table contains the given key.
    containskey: function(self, key: K): boolean

    --- Returns the number of elements in the table that satisfy predicate. If fn is not a function, counts the number of occurrences of predicate.
    count: function(self, predicate: V | function(element: V): boolean): integer

    --- Removes and returns an element from the table.
    -- Caution: Only affects the first element that is found.
    delete: function(self, element: V): V

    --- Returns the values of the table, extracted into an argument list. Like unpack, but for dictionary tables.
    extract: function(self): V...

    --- Searches for an element. If, instead of an element, a function is provided,
    -- will search for the first element to satisfy that function.
    find: function(self, predicate: V | function(element: V): boolean): K, V

    --- Searches keys of a table for the first element to satisfy predicate. Returns the key and value, if found.
    keyfind: function(self, predicate: function(key: K): boolean): K, V

    --- Returns the keys of a table as a Set.
    keyset: function(self): Set<K>

    --- Calls clear() on self, then reassigns all entries from other_table to it and returns self.
    -- Use this to update a table where all references to that table should update as well.
    reassign: function<Self is IKeyedTTable<K, V>>(self: Self, other_table: Self): Self

    --- Merges two dictionary tables and returns the result. Keys from other_table will overwrite existing keys.
    update: function<Self is IKeyedTTable<K, V>>(self: Self, other_table: Self): Self

    --- Returns the first element which satisfies element.attribute == predicate or, if predicate is a function, predicate(element.attribute) == true.
    with: function(self, attribute: string | number, predicate: any): V, K
end