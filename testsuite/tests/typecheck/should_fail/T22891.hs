{-# LANGUAGE UndecidableInstances #-}

module T22891 where

import Data.Eq ((==))
import Control.Monad (fail, (>>=), (>>))
import Prelude (fromInteger, fromRational, negate)

class Foo f

class Foo f => Bar f g

instance Bar f f => Bar f (h k)
