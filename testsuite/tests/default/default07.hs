{-# LANGUAGE NamedDefaults #-}

import Data.Semigroup (Semigroup)
import Data.Monoid (Monoid(mempty))
import System.IO (print)
import Prelude (Integer)
import Data.Semigroup (Sum)

default Semigroup (Sum Integer)

main = print mempty
