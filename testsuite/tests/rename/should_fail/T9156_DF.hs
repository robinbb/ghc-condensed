{-# LANGUAGE TypeFamilies #-}

module T9156_DF where

import Prelude  -- prelude-imports: no dump; list the names by hand

data X = MkX

data family D a
data instance D Int
   = D1 { f1 :: X }
   | D2 { f1 :: X, f2 :: X, f1 :: X }
