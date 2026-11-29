{-# LANGUAGE TypeAbstractions #-}

module T24604a where

import Prelude  -- prelude-imports: no dump; list the names by hand

import Data.Kind

type UF :: forall zk. zk -> Constraint
class UF @kk (xb :: k) where
    op :: (xs::kk) -> Bool
