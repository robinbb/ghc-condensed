{-# LANGUAGE GHC2021 #-}
module HaddockIssue849
  ( module Data.Functor.Identity
  , module Data.Maybe
  , module Data.Tuple
  ) where

import Data.Maybe (Maybe(Just, Nothing), maybe)
import Data.Tuple (curry, fst, snd, uncurry)

import qualified Data.Functor.Identity
import qualified Data.Maybe
import Data.Tuple (swap)
import qualified Data.Tuple
