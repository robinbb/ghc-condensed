-- This unit depends on the home unit of A alone, and base is hidden from it.
module B (T(..), Show) where

import A

data T = T Int deriving Show
