module T26615 where

import Data.Bool (Bool)
import Data.String (String)

import T26615a

f :: HashMap String a -> HashMap String b -> Bool
f = disjointSubtrees 0
