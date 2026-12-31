{-# LANGUAGE UndecidableInstances, StandaloneDeriving #-}

module T4896 where

import Prelude

import Data.Data

--instance Typeable1 Bar where
--  typeOf1 _ = mkTyConApp (mkTyCon "Main.Bar") []

class Foo a where
  data Bar a

data D a b = D Int a deriving (Data)

instance Foo (D a b) where
  data Bar (D a b) = B { l :: a } deriving (Eq, Ord, Read, Show, Data)

