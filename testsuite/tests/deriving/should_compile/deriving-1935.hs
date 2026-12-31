{-# LANGUAGE Haskell2010 #-}

-- #1935
-- See Note [Superclasses of derived instance] in GHC.Tc.Deriv

{-# OPTIONS -Wno-redundant-constraints #-}

module Foo where

 import Prelude

 import Data.Kind (Type)
 import Data.Data

 data Foo (a :: Type) = Foo
    deriving (Data)

 data T a = MkT (S a) deriving( Ord )

 instance Num a => Eq (T a) where
   (==) = error "==: not implemented"

 data S (a :: Type) = S
 instance Eq (S a) where
   (==) = error "==: not implemented"
 instance Ord (S a) where
   compare = error "compare: not implemented"


 