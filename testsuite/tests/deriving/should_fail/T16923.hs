{-# LANGUAGE DerivingVia #-}
module T16923 where

import Prelude  -- prelude-imports: no dump; list the names by hand

data Foo deriving () via Maybe Maybe
