{-# OPTIONS_GHC -fno-warn-redundant-constraints #-}

-- This one showed up a bug in pre-subsumption

module ShouldCompile where

import Data.List ((++))
import Data.Bool (Bool)
import Prelude (error)

class Data a where {}

type GenericQ r = forall a. Data a => a -> r

everything :: (r -> r -> r) -> GenericQ r 
everything k f  = error "urk"


-- | Get a list of all entities that meet a predicate
listify :: (r -> Bool) -> GenericQ [r]
listify p = everything (++) 
