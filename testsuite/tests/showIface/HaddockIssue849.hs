{-# LANGUAGE GHC2021 #-}
module HaddockIssue849
  ( module Data.Functor.Identity
  , module Data.Maybe
  , module Data.Tuple
  ) where

import Data.Maybe (Maybe(Just, Nothing), maybe)
import Data.Tuple (curry, fst, snd, uncurry)

import Data.Tuple (swap)

-- a module re-export that exports nothing is an error, so Identity is
-- imported unqualified
import Data.Functor.Identity (Identity(Identity))
import qualified Data.Maybe
import qualified Data.Tuple

-- an unused import is an error, and a module re-export is not a use
_u = (Data.Functor.Identity.Identity, Data.Maybe.fromMaybe, Data.Tuple.getSolo)
