-- | Import two conflicting @default Monoid@ declarations and override them

{-# LANGUAGE Haskell2010, NamedDefaults #-}

import Prelude  -- prelude-imports: no dump; list the names by hand
import Data.Monoid (Monoid, Product, Sum)
import ExportMonoidProduct ()
import ExportMonoidSum ()

default Monoid (Product Integer, Sum Integer)

main = print mempty
