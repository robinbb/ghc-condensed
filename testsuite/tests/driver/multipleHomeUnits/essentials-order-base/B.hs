-- A module in a unit that resolves known entities through base's
-- GHC.Essentials.
module B where

import Prelude  -- prelude-imports: no dump; list the names by hand

data T = A | C deriving (Eq, Show)

n :: Int
n = 42
