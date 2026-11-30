{-# LANGUAGE ExistentialQuantification #-}

-- NB: No deep subsumption

module T27210 where

import Data.Eq ((==))
import Control.Monad (fail, (>>=), (>>))
import Prelude (fromInteger, fromRational, negate)

data Parser a
  = forall x. BindP (Parser x) (x -> Parser a)

oneM :: Parser a -> ( forall x. (a -> Parser x) -> Parser x )
oneM = BindP
