
module Overlap14 where

import Prelude

import Data.Proxy

type family F a b c where
  F a a Int = Int
  F _ _ _   = Bool

foo :: Proxy b -> F b [b] Bool
foo _ = False
