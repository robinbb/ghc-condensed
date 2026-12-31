-- !!! tests stack stubbing: if "f" doesn't stub "ns",
-- !!! the program has a space leak.

module Main where

import Prelude

import qualified Data.List.NonEmpty as NE

main = f (putStr "a")
         (take 1000000 (repeat True))
         (putStr "b")

f a ns b = if maybe (error "last: empty list") NE.last (NE.nonEmpty ns) then a else b
