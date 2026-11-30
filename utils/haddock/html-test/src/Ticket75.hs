{-# LANGUAGE Haskell2010 #-}
{-# LANGUAGE TypeOperators #-}
module Ticket75 where

import GHC.Records (getField)

import Prelude

data a :- b = Q

-- | A reference to ':-'
f :: Int
f = undefined
