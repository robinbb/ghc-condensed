{-# LANGUAGE GADTs, TypeFamilies #-}

module Foo where

import Prelude  -- prelude-imports: no dump; list the names by hand

import GHC.Exts
import Data.Kind

type family F a :: RuntimeRep
type instance F Int = LiftedRep

data family T a :: TYPE (F a)

data instance T Int where
  MkT :: Int -> T Int

-- ASSERT error in HEAD
