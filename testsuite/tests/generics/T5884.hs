{-# LANGUAGE StandaloneDeriving, DeriveGeneric #-}

module T5884 where

import Prelude  -- prelude-imports: no dump; list the names by hand

import GHC.Generics
import T5884Other

deriving instance Generic (Pair a)
