-- !!! ds002 -- overlapping equations and guards
--
-- this tests "overlapping" variables and guards

module ShouldCompile where

import Data.Bool (Bool(True))

f x = x
f y = y
f z = z

g _x _y z | True = f z
        | True = f z
        | True = f z
g _x _y z | True = f z
        | True = f z
        | True = f z
