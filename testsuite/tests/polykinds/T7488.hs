{-# LANGUAGE GADTs              #-}

module T7488 where

import Data.Bool (Bool)

newtype A = A Bool
data B (x :: A)
