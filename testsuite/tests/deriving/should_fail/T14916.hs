{-# LANGUAGE DeriveAnyClass #-}
module T14916 where

import Prelude  -- prelude-imports: no dump; list the names by hand

import Data.Coerce
import Data.Typeable

data A = MkA deriving ((~) A)
data B = MkB deriving (Coercible B)
