{-# LANGUAGE ImpredicativeTypes #-}
module T2846 where

import Prelude (fromInteger)

import Prelude (Num)

x = [1,2,3] :: [Num a => a]
