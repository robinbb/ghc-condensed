module TH_ExplicitForAllRules_a (decls, hsToTh) where

import Control.Monad ((>>=))

import Data.Function (id, (.))
import Control.Monad (mapM)
import System.IO (print)

import Language.Haskell.TH

decls = [d| {-# RULES "example" forall a. forall (x :: a). id x = x #-} |]

hsToTh = do
  decls' <- runQ decls
  mapM (print . ppr) decls'
