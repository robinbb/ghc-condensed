{-# LANGUAGE TypeApplications #-}
{-# LANGUAGE TypeFamilies #-}
module T16356_Fail2 where

import Prelude  -- prelude-imports: no dump; list the names by hand

class C (a :: j) where
  type T (a :: j) (b :: k)
  type T @k @k a b = k
