{-# LANGUAGE TypeFamilies #-}
module T8557 where

import Data.Bool (Bool)

data family Sing (a :: k)
data instance Sing (a :: [k]) = SNil
data instance Sing Bool = SBool

