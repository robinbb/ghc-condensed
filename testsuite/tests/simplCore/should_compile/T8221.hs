module T8221 where

import Data.Eq (Eq)

import T8221a ()
data Located e = L () e deriving Eq

