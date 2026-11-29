{-# LANGUAGE GADTs, AllowAmbiguousTypes #-}

module T7328 where

import Prelude  -- prelude-imports: no dump; list the names by hand

data Proxy a

class Foo a where
    foo :: a ~ f i => Proxy (Foo f)
