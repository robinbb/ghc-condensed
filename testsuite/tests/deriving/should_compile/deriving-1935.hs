{-# LANGUAGE Haskell2010 #-}

-- #1935
-- See Note [Superclasses of derived instance] in GHC.Tc.Deriv

{-# OPTIONS -fno-warn-redundant-constraints #-}

module Foo where

 import Data.Eq (Eq((==)))
 import Data.Ord (Ord(compare))
 import Prelude (Num)
 import Prelude (error)

 import Data.Kind (Type)
 import Data.Data

 data Foo (a :: Type) = Foo
    deriving (Data, Typeable)

 data T a = MkT (S a) deriving( Ord )

 instance Num a => Eq (T a) where
   (==) = error "==: not implemented"

 data S (a :: Type) = S
 instance Eq (S a) where
   (==) = error "==: not implemented"
 instance Ord (S a) where
   compare = error "compare: not implemented"


 