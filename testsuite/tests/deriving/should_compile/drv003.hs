{-# OPTIONS -Wno-redundant-constraints #-}

-- !!! This is the example given in GHC.Tc.Deriv
--
module ShouldSucceed where

import Prelude

data T a b
  = C1 (Foo a) (Bar b) 
  | C2 Int (T b a) 
  | C3 (T a a)
  deriving Eq

data Foo a = MkFoo Double a deriving ()
instance (Eq a) => Eq (Foo a) where
  (==) = error "==: not implemented"

data Bar a = MkBar Int Int deriving ()
instance (Ping b) => Eq (Bar b) where
  (==) = error "==: not implemented"

class Ping a
