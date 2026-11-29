{-# LANGUAGE EmptyDataDecls #-}

module T20916 where

import Prelude  -- prelude-imports: no dump; list the names by hand

import Data.Kind

type T3 :: k -> k -> Type
data T3 (a :: p) (b :: q) = MkT
-- Should fail because p and q are bound the same kind variable
