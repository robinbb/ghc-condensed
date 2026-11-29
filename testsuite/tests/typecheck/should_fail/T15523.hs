{-# LANGUAGE StrictData #-}

module T15523 where

import Prelude  -- prelude-imports: no dump; list the names by hand

newtype Duration = Foo
data Literal = LitDuration Duration
