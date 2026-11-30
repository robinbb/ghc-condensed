{-# LANGUAGE ImplicitParams, MagicHash #-}

module T21327 where

import Data.Eq ((==))
import Control.Monad (fail, (>>=), (>>))
import Prelude (fromInteger, fromRational, negate)

import GHC.Exts

foo () = (?p :: Int#)
