{-# LANGUAGE StandaloneDeriving #-}

module T12245 where

import Data.Maybe (Maybe)
import Data.Bool (Bool)
import Data.Int (Int)

import Data.Data ( Data )

data Foo f = Foo (f Bool) (f Int)

deriving instance Data (Foo [])
deriving instance Data (Foo Maybe)
