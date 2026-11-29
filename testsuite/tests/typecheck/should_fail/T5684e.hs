{-# OPTIONS -XFunctionalDependencies -XUndecidableInstances #-}

module T5684 where

import Data.Bool (Bool(False, True))
import Prelude (undefined)

class B a b | a -> b where
  op :: a -> b -> ()

class A a | -> a

instance A b => B Bool b

flop5 =  [ op True undefined
         , op 'c' undefined
         , op False False
         ]
