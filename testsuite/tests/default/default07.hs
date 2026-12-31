{-# LANGUAGE NamedDefaults #-}

import Prelude
import Data.Semigroup (Sum)

default Semigroup (Sum Integer)

main = print mempty
