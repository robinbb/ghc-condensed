{-# LANGUAGE Haskell2010 #-}

-- #1935
-- See Note [Superclasses of derived instance] in GHC.Tc.Deriv

{-# OPTIONS -fno-warn-redundant-constraints #-}

module Foo where

 import Data.Eq (Eq)
 import Data.Ord (Ord)
 import Prelude (Num)

 import Data.Kind (Type)
 import Data.Data

 data Foo (a :: Type) = Foo
    deriving (Data, Typeable)

 data T a = MkT (S a) deriving( Ord )

 instance Num a => Eq (T a)

 data S (a :: Type) = S
 instance Eq (S a)
 instance Ord (S a)


 