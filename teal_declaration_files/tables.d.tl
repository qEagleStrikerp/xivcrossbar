require("tables_interfaces")

-- Note: To avoid getting multiple "type argument shadows previous declaration of 'T'" warnings, call require("tables") last, after all the other require()s-

--- Concrete implementation of KeyedTTable<K, V> intended to wrap a Map<K, V>. It is the only TTable type that can be constructed with T{}.
global record TTableMap<K, V> is IKeyedTTable<K, V>
    where (getmetatable(self) as IWindowerClassMetatable).__class == "Table"

    --- Applies mapping_function to all keys of the table and returns the resulting table.
    key_map: function<NewKey>(self, mapping_function: function(key: K): NewKey): TTableMap<NewKey, V>

    --- Applies mapping_function to all values of the table and returns the resulting table.
    map: function<NewValue>(self, mapping_function: function(element: V): NewValue): TTableMap<K, NewValue>
end

--- Constructs a TTableMap<K, V> from a given Map {K:V}.
-- The T{} function is only useful for wrapping a Map {K:V}. If you want to pass an array {T} instead,
-- use either List<T> or Set<T> by calling L{} or S{}, respectively.
-- Currently, Teal won't hinder you from passing an array into T{}, but you will get unexpected behavior, just don't do it.
global T: function<K, V>(map: {K:V}): TTableMap<K, V>