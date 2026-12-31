-- #17

module Temp (foo, bar, quux) where

import Prelude

top :: Int
top = 1

foo :: ()
foo = let True = True in ()

bar :: Int -> Int
bar _ = 1

quux :: Int
quux = 2
