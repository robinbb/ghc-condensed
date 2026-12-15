{-# LANGUAGE TypeFamilies #-}

module Overlap6 where

import Data.Eq ((==))
import Control.Monad (fail, (>>=), (>>))
import Prelude (fromInteger, fromRational, negate)

import Data.Bool (Bool(False, True))

type family And (a :: Bool) (b :: Bool) :: Bool where
  And False _ = False
  And True _ = False -- this is wrong!
  And _ False = False
  And x True = x
  And x x = x

data Proxy p = P

g :: Proxy x -> Proxy (And x True)
g x = x
