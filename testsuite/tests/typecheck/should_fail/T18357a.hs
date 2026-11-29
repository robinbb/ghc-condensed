{-# LANGUAGE UnliftedNewtypes, TypeFamilies, GADTs #-}

module T18357a where

import Prelude  -- prelude-imports: no dump; list the names by hand

import Data.Kind
import GHC.Exts

newtype T :: TYPE r where
  MkT :: Int -> T

