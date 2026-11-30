{-# LANGUAGE TemplateHaskell #-}
module TH_finalizer2M( f, g) where

import Control.Monad ((>>), (>>=))
import Prelude (fromInteger)

import Control.Monad (Monad(return))
import Data.Int (Int)
import System.IO (IO)

import Language.Haskell.TH.Syntax

g :: IO ()
g = $(do addModFinalizer (do d <- [d| f x = (2 :: Int) |]; addTopDecls d)
         [| return ()|]
     )
