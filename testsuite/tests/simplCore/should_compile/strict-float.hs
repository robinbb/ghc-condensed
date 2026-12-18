
-- Test from Kirsten Chevalier
-- Tests the "strict bindings getting floated to top" bug in the floater

module B (bernoulli) where

import Prelude (fromInteger, maybe, error)

import Data.List (iterate, map, zip)
import Data.Bool (Bool(True))
import Data.Function (id)
import qualified Data.List.NonEmpty as NE

powers = [2..] : powers 

neg_powers = map (zip (iterate id True)) powers

bernoulli = maybe (error "head: empty list") NE.head (NE.nonEmpty powers') 
  where powers' = maybe (error "head: empty list") NE.head (NE.nonEmpty neg_powers) 

