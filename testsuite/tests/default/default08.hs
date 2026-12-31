-- | Two constraints on the same type can be resolved to the same type

{-# LANGUAGE Haskell2010, NamedDefaults #-}

import Prelude
import Data.Foldable (toList)

default Foldable ([], Maybe)
default Functor ([], Maybe)

main = do
  print (toList $ pure 21)
  traverse print (pure 42)
