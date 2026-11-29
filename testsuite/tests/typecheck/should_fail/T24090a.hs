{-# LANGUAGE TypeAbstractions #-}
{-# LANGUAGE TypeFamilies #-}

module T24090a where

import Prelude  -- prelude-imports: no dump; list the names by hand

import GHC.Exts (Any)

type Foo :: a
type Foo = Any :: a
