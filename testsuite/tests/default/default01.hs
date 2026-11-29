{-# LANGUAGE NamedDefaults #-}

import Data.Monoid (Monoid(mempty))
import System.IO (print)
import Prelude (Integer)
import Data.Monoid (Sum)

default Monoid (Sum Integer)

main = print mempty
