{-# LANGUAGE Haskell2010 #-}
{-# LANGUAGE Safe #-}

-- Since Safe we require base package be trusted to compile
module CheckB where

import Prelude (fromInteger)

import Data.Function (($))
import Data.Int (Int)
import Prelude (Num((*)))

import CheckB_Aux

mainM :: Int -> Int
mainM n = trace "Allowed Leak" $ n * 2

