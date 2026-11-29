module T7906 where

import Prelude  -- prelude-imports: no dump; list the names by hand

class Foo f where
    foo :: f
{-# INLINABLE foo #-}
