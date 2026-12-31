{-# LANGUAGE StandaloneDeriving #-}
module Foo( T(..) ) where

import Prelude

-- #2378


newtype T f = MkT Int

