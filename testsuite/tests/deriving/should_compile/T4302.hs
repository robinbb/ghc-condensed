{-# LANGUAGE StandaloneDeriving, DeriveFunctor, DeriveFoldable, DeriveTraversable, EmptyDataDecls #-}  
module T4302 where  

import Prelude

import Data.Data

data Test a

deriving instance Eq (Test a) 
deriving instance Ord (Test a) 
deriving instance Data a => Data (Test a) 
deriving instance Functor Test 
deriving instance Foldable Test 
deriving instance Traversable Test  
