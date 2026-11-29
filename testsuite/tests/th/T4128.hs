{-# LANGUAGE TemplateHaskell #-}
module T4128 where

import Data.Function (($))
import Data.Functor (Functor(fmap))
import Control.Monad (Monad(return))

import Language.Haskell.TH
class C a where
data X = X
fmap return $ instanceD (cxt []) [t| C $(conT ''X) |] []
