{-# LANGUAGE GADTs                  #-}
{-# LANGUAGE TypeFamilyDependencies #-}
{-# LANGUAGE TypeOperators          #-}
{-# LANGUAGE ViewPatterns           #-}
{-# LANGUAGE UndecidableInstances   #-}

module T23162b where

import Data.Eq ((==))
import Control.Monad (fail, (>>=), (>>))
import Prelude (fromInteger, fromRational, negate)

import Data.Bool (Bool(True))
import Data.Int (Int)

import Data.Kind  ( Type )
import Data.Proxy

type family LV (as :: [Type]) (b :: Type) = (r :: Type) | r -> as b where
  LV (a ': as) b = a -> LV as b

eq :: a -> a -> ()
eq _ _y = ()

foo :: Proxy a -> b -> LV a b
foo = foo

bar :: (c->()) -> ()
bar =  bar

f1 :: Int -> ()
-- LV alpha Bool ~ LV alpha Char
f1 _ = bar (\y -> eq (foo y True) (foo y 'c'))

f2 :: Int -> ()
-- LV alpha Bool ~ Int -> LV alpha Char
f2 _ = bar (\y -> eq (foo y True) (\(_z::Int) -> foo y 'c'))


