{-# OPTIONS -XFunctionalDependencies -XUndecidableInstances #-}

module T5684b where

import Data.Eq ((==))
import Control.Monad (fail, (>>=), (>>))
import Prelude (fromInteger, fromRational, negate)

import Data.Bool (Bool(False, True))
import Prelude (undefined)
import Prelude (error)

class B a b | a -> b where
  op :: a -> b -> ()
  op = error "op: not implemented"

class A a | -> a

instance A b => B Bool b

flop2 =  [ op False False
         , op True undefined
         , op 'c' undefined
         ]
