-- !!! ds001 -- simple function and pattern bindings
--
-- this tests ultra-simple function and pattern bindings (no patterns)

module ShouldCompile where

-- simple function bindings

f x = x

g _ _ z = f z

j w x _ z = g w x z

h _ y = f' y
  where
    f' a' _ = a'

-- simple pattern bindings

a = b

b = f

c = c
