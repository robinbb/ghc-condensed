{-# LANGUAGE MagicHash #-}
module T18291 where

import Prelude (fromInteger)

import Data.Function (($))
import Data.Int (Int)

import GHC.Magic

hi :: Int
hi = runRW# $ \_ -> 42
