{-# LANGUAGE TypeFamilies #-}

-- #2334

module Test where

import Prelude  -- prelude-imports: no dump; list the names by hand

data family F r

newtype instance F ()  = F () () deriving Eq
newtype instance F Int  = H deriving Eq

data instance F Bool = K1
data instance F Bool = K2



