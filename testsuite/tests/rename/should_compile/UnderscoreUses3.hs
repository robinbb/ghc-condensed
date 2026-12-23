-- What stays accepted: a binding named with an underscore that is
-- referenced makes what it mentions used (g, through _helper), and one
-- that nothing references may mention imported names, as a check that an
-- instance exists does (_showInt).
module UnderscoreUses3 (h) where

import Prelude (Int, Show(show), String, (+), fromInteger)

h :: Int -> Int
h x = _helper x

_helper :: Int -> Int
_helper = g

g :: Int -> Int
g x = x + 1

_showInt :: Int -> String
_showInt = show
