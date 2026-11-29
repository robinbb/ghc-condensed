{-# LANGUAGE TemplateHaskell #-}

module T1476b where

import Data.Function (($))
import Control.Monad (Monad(return))

import Language.Haskell.TH

baz = [| \ $( return $ VarP $ mkName "x" ) -> x |]

