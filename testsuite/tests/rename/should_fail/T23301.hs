{-# LANGUAGE TypeFamilies #-}

module T23301 where

import Prelude  -- prelude-imports: no dump; list the names by hand

data family D a
data instance D Int  = MkD1 { fld :: Int } | MkD1b | MkD1c { fld :: Int, bar :: Bool }
data instance D Bool = MkD2 { fld :: Bool }

foo = fld
