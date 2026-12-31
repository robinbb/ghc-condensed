{-# LANGUAGE NamedDefaults #-}

import Prelude
import Data.Monoid (Sum)

default Monoid (Sum Integer)

main = print mempty
