{-# LANGUAGE TypeApplications #-}
{-# LANGUAGE TypeFamilies #-}
module T16356_Fail1 where

import Prelude  -- prelude-imports: no dump; list the names by hand

import Data.Kind

class C (a :: j) where
  type T (a :: j)
  type T @Type a = Maybe a
