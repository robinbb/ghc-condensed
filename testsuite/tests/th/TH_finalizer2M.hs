{-# LANGUAGE TemplateHaskell #-}
module TH_finalizer2M( f, g) where

import Prelude

import Language.Haskell.TH.Syntax

g :: IO ()
g = $(do addModFinalizer (do d <- [d| f _ = (2 :: Int) |]; addTopDecls d)
         [| return ()|]
     )
