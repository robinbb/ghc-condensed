{-# LANGUAGE TypeFamilies #-}
module T8557 where

data family Sing (a :: k)
data instance Sing (_ :: [_]) = SNil

x :: Sing '[]
x = SNil
