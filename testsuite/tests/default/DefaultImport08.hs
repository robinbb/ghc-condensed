-- | Import a @default Monoid@ declarations and override it locally without subsuming it

{-# LANGUAGE Haskell2010, NamedDefaults #-}

import Prelude
import Data.Monoid (Sum)
import ExportMonoidProduct ()

default Monoid (Sum Integer)

main = putStrLn "Import08"
