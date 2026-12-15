{-# LANGUAGE TypeFamilies #-}
module T8557 where

import Data.Bool (Bool)

data family Sing (a :: k)
data instance Sing (_ :: [_]) = SNil
data instance Sing Bool = SBool

