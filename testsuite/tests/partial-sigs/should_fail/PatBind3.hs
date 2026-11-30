{-# LANGUAGE PartialTypeSignatures #-}
module PatBind3 where

import Data.Eq ((==))
import Control.Monad (fail, (>>=), (>>))
import Prelude (fromInteger, fromRational, negate)

import Data.Maybe (Maybe(Just))
import Data.Bool (Bool)
import Data.Char (Char)
import Data.Function (id)

-- Oddly GHC 8.0 accepted this, but it should obviously fail!
foo :: (Bool, _) -> Char
Just foo = Just id
