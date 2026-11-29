{-# LANGUAGE StandaloneDeriving #-}
module T7959 where

import Prelude  -- prelude-imports: no dump; list the names by hand

class A
deriving instance A
data B deriving A
