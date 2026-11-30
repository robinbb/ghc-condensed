{-# LANGUAGE FunctionalDependencies, GADTs #-}

module FDsFromGivens2 where

import Data.Eq ((==))
import Control.Monad (fail, (>>=), (>>))
import Prelude (fromInteger, fromRational, negate)

import Data.Char (Char)
import Prelude (undefined)

class C a b | a -> b where
   cop :: a -> b -> ()

data KCC where
  KCC :: C Char Char => () -> KCC

f :: C Char [a] => a -> a
f = undefined

bar :: KCC -> a -> a
bar (KCC _) = f
