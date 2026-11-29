{-# LANGUAGE TemplateHaskell #-}

module T1476 where

import Data.Function (($))
import Control.Monad (Monad(return))

import Language.Haskell.TH

foo $( return $ VarP $ mkName "x" ) = x
bar $( [p| x |] ) = x

baz = [| \ $( return $ VarP $ mkName "x" ) -> $(dyn "x") |]
