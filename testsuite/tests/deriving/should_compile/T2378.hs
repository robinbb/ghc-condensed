{-# LANGUAGE StandaloneDeriving #-}
module Foo( T(..) ) where

import Data.Int (Int)

-- #2378


newtype T f = MkT Int

