{-# OPTIONS -XFunctionalDependencies -XUndecidableInstances #-}

module T5684 where

import Prelude

class B a b | a -> b where
  op :: a -> b -> ()
  op = error "op: not implemented"

class A a | -> a

instance A b => B Bool b

flop3 =  [ op 'c' undefined
         , op True undefined
         , op False False
         ]
