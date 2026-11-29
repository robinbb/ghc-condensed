{-# LANGUAGE TypeFamilies #-}
module T16110_Fail3 where

import Prelude  -- prelude-imports: no dump; list the names by hand

import Data.Kind

-- Ensure that kind variables don't leak into error messages if they're not
-- pertitent to the issue at hand
class C (a :: j) where
  type T (a :: j) (b :: Type)
  type T a Int = Int
