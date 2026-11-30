{-# LANGUAGE TypeOperators #-}
module A where

import Prelude (fromInteger)

import Data.Int (Int)

import B ((:-))

-- assumes :- is right-associative
f :: Int :- Int :- Int
f = (1,(2,3))

