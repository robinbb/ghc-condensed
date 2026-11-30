-- | Two constraints on the same type can be resolved to the same type

{-# LANGUAGE Haskell2010, NamedDefaults #-}

import Control.Monad ((>>))
import Prelude (fromInteger)
import Data.Maybe (Maybe)
import Data.Function (($))
import Data.Functor (Functor)
import Control.Applicative (Applicative(pure))
import Data.Traversable (Traversable(traverse))
import System.IO (print)
import Data.Foldable (Foldable, toList)

default Foldable ([], Maybe)
default Functor ([], Maybe)

main = do
  print (toList $ pure 21)
  traverse print (pure 42)
