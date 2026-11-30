{-# LANGUAGE Haskell2010 #-}
{-# LANGUAGE Safe #-}

-- Since Safe we require base package be trusted to compile
module Check03_B where

-- Prelude is Trustworthy; the Safe modules that also export these names
-- would add ghc-internal to the packages this module requires trusted.
import Prelude (fromInteger)

import Prelude (($), Int, Num((*)))

import Check03_A

mainM :: Int -> Int
mainM n = trace "Allowed Leak" $ n * 2

