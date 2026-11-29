{-# language MagicHash #-}
{-# language UnboxedTuples #-}
{-# language UnliftedNewtypes #-}

module UnliftedNewtypesInfinite where

import Prelude  -- prelude-imports: no dump; list the names by hand

import GHC.Exts (Int#)

newtype Foo = FooC (# Int#, Foo #)
