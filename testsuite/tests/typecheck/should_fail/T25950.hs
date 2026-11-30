{-# LANGUAGE PartialTypeSignatures #-}

module T25950 where

import Data.Eq ((==))
import Control.Monad (fail, (>>=), (>>))
import Prelude (fromInteger, fromRational, negate)

import Data.Function (id, ($))

fails :: _ => a
fails = id $ ()
