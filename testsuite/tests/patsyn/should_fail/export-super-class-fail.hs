{-# LANGUAGE PatternSynonyms #-}
{-# LANGUAGE GADTs #-}
{-# LANGUAGE ViewPatterns #-}

module Foo ( B(P) ) where

import Data.Bool (Bool(True))
import Data.Eq (Eq((==)))
import Data.Int (Int)
import Prelude (type (~))

class (f ~ A) => C f a where
  build :: a -> f a
  destruct :: f a -> a

data A a = A a

data B a = B a

-- B's constructor stays unexported; this instance uses it (an unused name is an error here).
instance Eq (B a) where
  B _ == B _ = True

instance C A Int where
  build n = A n
  destruct (A n) = n


pattern P :: C f a => a -> f a
pattern P x <- (destruct -> x)
  where
        P x = build x
