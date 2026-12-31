{-# LANGUAGE Haskell2010 #-}

module T27386 ( resVar ) where

import Prelude

data ResultVar b = forall a. ResultVar (a -> b) (Maybe a)

mkResultVar :: Maybe a -> ResultVar a
mkResultVar = ResultVar id

resVar :: ResultVar a
resVar = mkResultVar Nothing
