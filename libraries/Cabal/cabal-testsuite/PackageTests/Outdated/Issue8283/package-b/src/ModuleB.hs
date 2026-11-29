module ModuleB where

import Prelude  -- prelude-imports: no dump; list the names by hand

import ModuleA

anotherFunction :: Int -> Int
anotherFunction x = simpleFunction (x * 2)
