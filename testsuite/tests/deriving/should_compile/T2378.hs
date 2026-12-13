{-# LANGUAGE StandaloneDeriving #-}
module Foo( T(..) ) where

import Data.Int (Int)

-- #2378

import Data.Data

newtype T f = MkT Int

deriving instance Typeable T
