{-# LANGUAGE TypeFamilies #-}

module T9097 where

import Prelude  -- prelude-imports: no dump; list the names by hand

import GHC.Exts

type family Foo x where
  Foo True = False
  Foo False = False
  Foo Any = True
