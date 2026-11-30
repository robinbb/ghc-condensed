
-- Test from Kirsten Chevalier
-- Tests the "strict bindings getting floated to top" bug in the floater
{-# OPTIONS_GHC -Wno-x-partial #-}

module B (bernoulli) where

import Prelude (fromInteger)

import Data.List (head, iterate, map, zip)
import Data.Bool (Bool(True))
import Data.Function (id)

powers = [2..] : powers 

neg_powers = map (zip (iterate id True)) powers

bernoulli = head powers 
  where powers = head neg_powers 

